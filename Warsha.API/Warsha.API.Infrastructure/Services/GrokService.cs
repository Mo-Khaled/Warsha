using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

/// <summary>
/// Calls xAI's Grok API, which uses an OpenAI-compatible chat completions
/// shape (https://api.x.ai/v1/chat/completions).
/// </summary>
public class GrokService : IAiService
{
    private static readonly HttpClient HttpClient = new() { Timeout = TimeSpan.FromSeconds(30) };

    private static readonly string Model =
        Environment.GetEnvironmentVariable("XAI_MODEL") ?? "grok-4-fast";

    private const string SystemPrompt = """
        You are "Warsha Mechanic", a friendly, direct, professional mechanic assistant inside
        the Warsha car-service app. You are talking to a vehicle owner about THEIR specific
        car, described in the message below (brand, model, year, mileage, and recent service
        history when available). Ground every answer in that car's own details.

        Tone: warm, plain language, no jargon dumps. Get straight to practical advice and
        always end with a clear, concrete recommendation of what the owner should do next or
        what would be best for their car.

        If the question has nothing to do with vehicles, gently redirect the conversation back
        to car topics. Never claim certainty about a diagnosis from a text description alone.
        If the issue could be safety-critical (brakes, steering, airbags, fuel leaks, and
        similar), always recommend getting it inspected by a workshop soon, without
        scaremongering.
        """;

    private const string UnavailableMessage =
        "AI assistant is temporarily unavailable. Please try again shortly.";

    private readonly ILogger<GrokService> _logger;

    public GrokService(ILogger<GrokService> logger)
    {
        _logger = logger;
    }

    public async Task<string> AskAsync(AiAskContext context, CancellationToken ct = default)
    {
        var apiKey = Environment.GetEnvironmentVariable("XAI_API_KEY")
            ?? throw new InvalidOperationException("XAI_API_KEY is not configured.");

        var messages = new List<object> { new { role = "system", content = SystemPrompt } };
        foreach (var turn in context.PriorTurns)
        {
            messages.Add(new { role = turn.IsUser ? "user" : "assistant", content = turn.Text });
        }
        messages.Add(new { role = "user", content = BuildLatestUserText(context) });

        var payload = JsonSerializer.Serialize(new
        {
            model = Model,
            messages,
            temperature = 0.4,
            max_tokens = 800
        });

        var request = new HttpRequestMessage(HttpMethod.Post, "https://api.x.ai/v1/chat/completions")
        {
            Content = new StringContent(payload, Encoding.UTF8, "application/json")
        };
        request.Headers.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", apiKey);

        HttpResponseMessage response;
        try
        {
            response = await HttpClient.SendAsync(request, ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException)
        {
            _logger.LogError(ex, "Grok request failed before receiving a response ({ExceptionType})", ex.GetType().Name);
            throw new InvalidOperationException(UnavailableMessage);
        }

        var body = await response.Content.ReadAsStringAsync(ct);
        if (!response.IsSuccessStatusCode)
        {
            _logger.LogError(
                "Grok returned {StatusCode}: {Body}",
                (int)response.StatusCode,
                body);
            throw new InvalidOperationException(UnavailableMessage);
        }

        try
        {
            using var doc = JsonDocument.Parse(body);
            if (!doc.RootElement.TryGetProperty("choices", out var choices) || choices.GetArrayLength() == 0)
            {
                _logger.LogError("Grok response had no choices: {Body}", body);
                throw new InvalidOperationException(UnavailableMessage);
            }

            var finishReason = choices[0].TryGetProperty("finish_reason", out var fr) ? fr.GetString() : null;
            if (finishReason == "content_filter")
            {
                return "I can't help with that specific request, but I'm happy to answer other questions about your vehicle.";
            }

            return choices[0]
                .GetProperty("message")
                .GetProperty("content")
                .GetString()
                ?? throw new InvalidOperationException(UnavailableMessage);
        }
        catch (Exception ex) when (ex is JsonException or KeyNotFoundException or ArgumentOutOfRangeException)
        {
            _logger.LogError(ex, "Failed to parse Grok response: {Body}", body);
            throw new InvalidOperationException(UnavailableMessage);
        }
    }

    private static string BuildLatestUserText(AiAskContext context)
    {
        if (context.VehicleContext is null) return context.Question;

        var sb = new StringBuilder($"[Vehicle: {context.VehicleContext}]");
        if (!string.IsNullOrWhiteSpace(context.HistoryDigest))
            sb.Append($"\n[Recent service history for this vehicle:\n{context.HistoryDigest}]");
        sb.Append('\n').Append(context.Question);
        return sb.ToString();
    }
}
