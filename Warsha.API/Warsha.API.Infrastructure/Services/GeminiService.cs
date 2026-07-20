using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class GeminiService : IAiService
{
    private static readonly HttpClient HttpClient = new() { Timeout = TimeSpan.FromSeconds(30) };

    private static readonly string Model =
        Environment.GetEnvironmentVariable("GEMINI_MODEL") ?? "gemini-2.0-flash";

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

    private readonly ILogger<GeminiService> _logger;

    public GeminiService(ILogger<GeminiService> logger)
    {
        _logger = logger;
    }

    public async Task<string> AskAsync(AiAskContext context, CancellationToken ct = default)
    {
        var apiKey = Environment.GetEnvironmentVariable("GEMINI_API_KEY")
            ?? throw new InvalidOperationException("GEMINI_API_KEY is not configured.");

        var contents = new List<object>();
        foreach (var turn in context.PriorTurns)
        {
            contents.Add(new
            {
                role = turn.IsUser ? "user" : "model",
                parts = new[] { new { text = turn.Text } }
            });
        }

        var latestUserText = BuildLatestUserText(context);
        contents.Add(new { role = "user", parts = new[] { new { text = latestUserText } } });

        var payload = JsonSerializer.Serialize(new
        {
            system_instruction = new { parts = new[] { new { text = SystemPrompt } } },
            contents,
            generationConfig = new { temperature = 0.4, maxOutputTokens = 800 }
        });

        var url = $"https://generativelanguage.googleapis.com/v1beta/models/{Model}:generateContent";
        var request = new HttpRequestMessage(HttpMethod.Post, url)
        {
            Content = new StringContent(payload, Encoding.UTF8, "application/json")
        };
        request.Headers.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
        request.Headers.Add("x-goog-api-key", apiKey);

        HttpResponseMessage response;
        try
        {
            response = await HttpClient.SendAsync(request, ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException)
        {
            _logger.LogError(ex, "Gemini request failed before receiving a response ({ExceptionType})", ex.GetType().Name);
            throw new InvalidOperationException(UnavailableMessage);
        }

        var body = await response.Content.ReadAsStringAsync(ct);
        if (!response.IsSuccessStatusCode)
        {
            _logger.LogError(
                "Gemini returned {StatusCode}: {Body}",
                (int)response.StatusCode,
                body);
            throw new InvalidOperationException(UnavailableMessage);
        }

        try
        {
            using var doc = JsonDocument.Parse(body);
            if (!doc.RootElement.TryGetProperty("candidates", out var candidates) || candidates.GetArrayLength() == 0)
            {
                _logger.LogError("Gemini response had no candidates: {Body}", body);
                throw new InvalidOperationException(UnavailableMessage);
            }

            var candidate = candidates[0];
            if (candidate.TryGetProperty("finishReason", out var finishReason) &&
                finishReason.GetString() == "SAFETY")
            {
                return "I can't help with that specific request, but I'm happy to answer other questions about your vehicle.";
            }

            return candidate
                .GetProperty("content")
                .GetProperty("parts")[0]
                .GetProperty("text")
                .GetString()
                ?? throw new InvalidOperationException(UnavailableMessage);
        }
        catch (Exception ex) when (ex is JsonException or KeyNotFoundException or ArgumentOutOfRangeException)
        {
            _logger.LogError(ex, "Failed to parse Gemini response: {Body}", body);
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
