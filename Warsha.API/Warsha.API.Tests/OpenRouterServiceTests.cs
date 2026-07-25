using System.Net;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Logging.Abstractions;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.Tests;

public class OpenRouterServiceTests
{
    [Fact]
    public async Task ResearchesOnlySanitizedVehicleIdentityAndCachesDossier()
    {
        var handler = new QueueHandler(
            Completion(
                "Verified dossier",
                sources:
                [
                    ("BYD official", "https://www.byd.com/example"),
                    ("Unsafe", "http://example.com/unsafe")
                ]),
            Completion("First grounded answer"),
            Completion("Second grounded answer"));
        var service = CreateService(handler, new MemoryCacheService());
        var context = Context(
            "What do you know about my car? Contact me at private@example.com",
            vehicle: Vehicle());

        var first = await service.AskAsync(context);
        var second = await service.AskAsync(
            context with { Question = "Tell me about its specifications" });

        Assert.Equal(3, handler.Payloads.Count);
        Assert.Contains("BYD Leopard 7", handler.Payloads[0]);
        Assert.DoesNotContain("private@example.com", handler.Payloads[0]);
        Assert.Contains("\"plugins\"", handler.Payloads[0]);
        Assert.DoesNotContain("\"plugins\"", handler.Payloads[1]);
        Assert.DoesNotContain("\"plugins\"", handler.Payloads[2]);
        Assert.Contains("Verified dossier", handler.Payloads[1]);
        Assert.Single(first.Sources);
        Assert.Equal("https://www.byd.com/example", first.Sources[0].Url);
        Assert.Single(second.Sources);
    }

    [Fact]
    public async Task UsesQuestionLanguageAndFallsBackToUiLanguageForAmbiguousInput()
    {
        var handler = new QueueHandler(Completion("تمام"));
        var service = CreateService(handler, new MemoryCacheService());

        await service.AskAsync(Context("؟؟؟", uiLanguage: "ar"));

        Assert.Contains("[Required response language: Arabic]", handler.Payloads.Single());
    }

    [Fact]
    public async Task ContinuesOnceWhenProviderStopsAtTokenLimit()
    {
        var handler = new QueueHandler(
            Completion("The first part", finishReason: "length"),
            Completion("finishes here."));
        var service = CreateService(handler, new MemoryCacheService());

        var result = await service.AskAsync(Context("Explain this warning light"));

        Assert.Equal("The first part\nfinishes here.", result.Text);
        Assert.Equal(2, handler.Payloads.Count);
        Assert.Contains("The first part", handler.Payloads[1]);
    }

    private static OpenRouterService CreateService(
        QueueHandler handler,
        ICacheService cache) =>
        new(
            NullLogger<OpenRouterService>.Instance,
            cache,
            new HttpClient(handler) { Timeout = TimeSpan.FromSeconds(5) },
            "test-key");

    private static AiAskContext Context(
        string question,
        AiVehicleContext? vehicle = null,
        string? uiLanguage = "en") =>
        new(
            question,
            vehicle is null
                ? null
                : $"{vehicle.BrandName} {vehicle.ModelName} ({vehicle.Year})",
            vehicle,
            null,
            [],
            uiLanguage);

    private static AiVehicleContext Vehicle() =>
        new(
            Guid.Parse("11111111-1111-1111-1111-111111111111"),
            Guid.Parse("22222222-2222-2222-2222-222222222222"),
            "BYD",
            "بي واي دي",
            "Leopard 7",
            "ليوبارد 7",
            2026,
            100);

    private static string Completion(
        string text,
        string finishReason = "stop",
        IReadOnlyList<(string Title, string Url)>? sources = null)
    {
        var annotations = sources?.Select(source => new
        {
            type = "url_citation",
            url_citation = new
            {
                url = source.Url,
                title = source.Title,
                content = "Verified"
            }
        }).ToArray() ?? [];
        return JsonSerializer.Serialize(new
        {
            choices = new[]
            {
                new
                {
                    finish_reason = finishReason,
                    message = new { content = text, annotations }
                }
            },
            usage = new { total_tokens = 50, cost = 0.001m }
        });
    }

    private sealed class QueueHandler(params string[] responses) : HttpMessageHandler
    {
        private readonly Queue<string> _responses = new(responses);
        public List<string> Payloads { get; } = [];

        protected override async Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken)
        {
            Payloads.Add(
                await request.Content!.ReadAsStringAsync(cancellationToken));
            if (_responses.Count == 0)
                throw new InvalidOperationException("No response configured.");

            return new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = new StringContent(
                    _responses.Dequeue(),
                    Encoding.UTF8,
                    "application/json")
            };
        }
    }

    private sealed class MemoryCacheService : ICacheService
    {
        private readonly Dictionary<string, object> _values = [];

        public Task<T?> GetAsync<T>(string key, CancellationToken ct = default) =>
            Task.FromResult(
                _values.TryGetValue(key, out var value) ? (T?)value : default);

        public Task SetAsync<T>(
            string key,
            T value,
            TimeSpan? expiration = null,
            CancellationToken ct = default)
        {
            _values[key] = value!;
            return Task.CompletedTask;
        }

        public Task RemoveAsync(string key, CancellationToken ct = default)
        {
            _values.Remove(key);
            return Task.CompletedTask;
        }

        public Task RemoveByPrefixAsync(
            string prefix,
            CancellationToken ct = default)
        {
            foreach (var key in _values.Keys
                         .Where(key => key.StartsWith(prefix))
                         .ToList())
                _values.Remove(key);
            return Task.CompletedTask;
        }

        public async Task<T?> GetOrSetAsync<T>(
            string key,
            Func<Task<T>> factory,
            TimeSpan? expiration = null,
            CancellationToken ct = default)
        {
            var cached = await GetAsync<T>(key, ct);
            if (cached is not null) return cached;
            var value = await factory();
            await SetAsync(key, value, expiration, ct);
            return value;
        }

        public Task TrackKeyAsync(
            string setKey,
            string key,
            TimeSpan? expiration = null,
            CancellationToken ct = default) => Task.CompletedTask;

        public Task RemoveTrackedAsync(
            string setKey,
            CancellationToken ct = default) => Task.CompletedTask;

        public Task<bool> LockAsync(string key, TimeSpan expiry) =>
            Task.FromResult(true);

        public Task UnlockAsync(string key) => Task.CompletedTask;
    }
}
