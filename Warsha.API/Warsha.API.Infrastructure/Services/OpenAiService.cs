using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class OpenAiService : IAiService
{
    private static readonly HttpClient HttpClient = new();
    private const string Model = "gpt-4o-mini";

    private const string SystemPrompt =
        "You are Warsha's in-app vehicle maintenance assistant. Answer questions about " +
        "car maintenance, diagnostics, and repair in a clear, concise way for a non-expert " +
        "vehicle owner. If the question is unrelated to vehicles, politely redirect the " +
        "user back to vehicle topics. Always recommend consulting a professional mechanic " +
        "for anything safety-critical.";

    public async Task<string> AskAsync(string question, string? vehicleContext, CancellationToken ct = default)
    {
        var apiKey = Environment.GetEnvironmentVariable("OPENAI_API_KEY")
            ?? throw new InvalidOperationException("OPENAI_API_KEY is not configured.");

        var userMessage = vehicleContext is null
            ? question
            : $"[Vehicle: {vehicleContext}]\n{question}";

        var payload = JsonSerializer.Serialize(new
        {
            model = Model,
            messages = new[]
            {
                new { role = "system", content = SystemPrompt },
                new { role = "user", content = userMessage }
            }
        });

        var request = new HttpRequestMessage(HttpMethod.Post, "https://api.openai.com/v1/chat/completions")
        {
            Content = new StringContent(payload, Encoding.UTF8, "application/json")
        };
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", apiKey);

        HttpResponseMessage response;
        try
        {
            response = await HttpClient.SendAsync(request, ct);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException)
        {
            throw new InvalidOperationException("AI assistant is temporarily unavailable. Please try again shortly.");
        }

        var body = await response.Content.ReadAsStringAsync(ct);
        if (!response.IsSuccessStatusCode)
            throw new InvalidOperationException("AI assistant is temporarily unavailable. Please try again shortly.");

        using var doc = JsonDocument.Parse(body);
        return doc.RootElement
            .GetProperty("choices")[0]
            .GetProperty("message")
            .GetProperty("content")
            .GetString()
            ?? throw new InvalidOperationException("AI assistant is temporarily unavailable. Please try again shortly.");
    }
}
