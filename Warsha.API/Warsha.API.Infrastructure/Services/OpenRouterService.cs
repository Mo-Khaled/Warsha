using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

/// <summary>
/// Calls OpenRouter, which uses an OpenAI-compatible chat completions shape
/// (https://openrouter.ai/api/v1/chat/completions) and proxies many
/// underlying models, including free-tier ones that need no billing setup.
/// </summary>
public class OpenRouterService : IAiService
{
    private static readonly HttpClient HttpClient = new() { Timeout = TimeSpan.FromSeconds(30) };

    // A free-tier model by default so a fresh API key works with no billing
    // setup — verified working directly against OpenRouter's API. Override
    // via OPENROUTER_MODEL if this one is retired (check openrouter.ai/models
    // for currently-live ":free" models) or you'd rather use a paid model.
    private static readonly string Model =
        Environment.GetEnvironmentVariable("OPENROUTER_MODEL") ?? "openai/gpt-oss-20b:free";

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

    private readonly ILogger<OpenRouterService> _logger;

    public OpenRouterService(ILogger<OpenRouterService> logger)
    {
        _logger = logger;
    }

    public async Task<string> AskAsync(AiAskContext context, CancellationToken ct = default)
    {
        var apiKey = Environment.GetEnvironmentVariable("OPENROUTER_API_KEY")
            ?? throw new InvalidOperationException("OPENROUTER_API_KEY is not configured.");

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
            // This model spends part of its budget on hidden reasoning
            // before the visible answer, so the cap needs headroom beyond
            // the target answer length to avoid truncating mid-response.
            max_tokens = 1200
        });

        var request = new HttpRequestMessage(HttpMethod.Post, "https://openrouter.ai/api/v1/chat/completions")
        {
            Content = new StringContent(payload, Encoding.UTF8, "application/json")
        };
        request.Headers.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", apiKey);
        // Recommended by OpenRouter for attributing usage; harmless if omitted server-side.
        request.Headers.Add("HTTP-Referer", "https://warsha.app");
        request.Headers.Add("X-Title", "Warsha");

        HttpResponseMessage response;
        try
        {
            response = await HttpClient.SendAsync(request, ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException)
        {
            _logger.LogError(ex, "OpenRouter request failed before receiving a response ({ExceptionType})", ex.GetType().Name);
            throw new InvalidOperationException(UnavailableMessage);
        }

        var body = await response.Content.ReadAsStringAsync(ct);
        if (!response.IsSuccessStatusCode)
        {
            _logger.LogError(
                "OpenRouter returned {StatusCode}: {Body}",
                (int)response.StatusCode,
                body);
            throw new InvalidOperationException(UnavailableMessage);
        }

        try
        {
            using var doc = JsonDocument.Parse(body);
            if (!doc.RootElement.TryGetProperty("choices", out var choices) || choices.GetArrayLength() == 0)
            {
                _logger.LogError("OpenRouter response had no choices: {Body}", body);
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
            _logger.LogError(ex, "Failed to parse OpenRouter response: {Body}", body);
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
