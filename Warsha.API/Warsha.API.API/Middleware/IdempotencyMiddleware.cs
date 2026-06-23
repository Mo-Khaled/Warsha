using System.Security.Claims;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.API.Middleware;

public class IdempotencyMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<IdempotencyMiddleware> _logger;
    private static readonly HashSet<string> IdempotentMethods = new(StringComparer.OrdinalIgnoreCase)
    {
        "POST", "PUT", "PATCH"
    };
    private static readonly TimeSpan KeyExpiration = TimeSpan.FromHours(24);
    private static readonly TimeSpan LockExpiry = TimeSpan.FromSeconds(30);
    private static readonly TimeSpan LockWaitTimeout = TimeSpan.FromSeconds(5);

    public IdempotencyMiddleware(RequestDelegate next, ILogger<IdempotencyMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context, ICacheService cache)
    {
        if (!IdempotentMethods.Contains(context.Request.Method))
        {
            await _next(context);
            return;
        }

        if (!context.Request.Headers.TryGetValue("Idempotency-Key", out var idempotencyKey)
            || string.IsNullOrWhiteSpace(idempotencyKey))
        {
            await _next(context);
            return;
        }

        var userId = context.User.FindFirstValue("user_id") ?? "anonymous";
        var method = context.Request.Method;
        var path = context.Request.Path.Value ?? "/";
        var cacheKey = $"idempotency:{userId}:{method}:{path}:{idempotencyKey}";
        var lockKey = $"lock:{cacheKey}";

        try
        {
            var cached = await cache.GetAsync<IdempotencyEntry>(cacheKey);
            if (cached is not null)
            {
                _logger.LogDebug("Idempotency HIT: {CacheKey}", cacheKey);
                context.Response.StatusCode = cached.StatusCode;
                context.Response.ContentType = cached.ContentType ?? "application/json";
                foreach (var header in cached.Headers)
                    context.Response.Headers[header.Key] = header.Value;

                if (cached.Body is not null)
                    await context.Response.WriteAsync(cached.Body);
                return;
            }

            var lockAcquired = await cache.LockAsync(lockKey, LockExpiry);
            if (!lockAcquired)
            {
                var waited = await WaitForCachedResponse(cache, cacheKey, LockWaitTimeout);
                if (waited is not null)
                {
                    context.Response.StatusCode = waited.StatusCode;
                    context.Response.ContentType = waited.ContentType ?? "application/json";
                    foreach (var header in waited.Headers)
                        context.Response.Headers[header.Key] = header.Value;
                    if (waited.Body is not null)
                        await context.Response.WriteAsync(waited.Body);
                    return;
                }
            }

            try
            {
                var originalBodyStream = context.Response.Body;
                using var memoryStream = new MemoryStream();
                context.Response.Body = memoryStream;

                await _next(context);

                memoryStream.Seek(0, SeekOrigin.Begin);
                var responseBody = await new StreamReader(memoryStream).ReadToEndAsync();

                if (context.Response.StatusCode >= 200 && context.Response.StatusCode < 300)
                {
                    var entry = new IdempotencyEntry
                    {
                        StatusCode = context.Response.StatusCode,
                        ContentType = context.Response.ContentType,
                        Body = responseBody,
                        Headers = context.Response.Headers
                            .Where(h => !h.Key.StartsWith("Transfer-", StringComparison.OrdinalIgnoreCase))
                            .ToDictionary(h => h.Key, h => h.Value.ToString())
                    };
                    await cache.SetAsync(cacheKey, entry, KeyExpiration);
                }

                memoryStream.Seek(0, SeekOrigin.Begin);
                await memoryStream.CopyToAsync(originalBodyStream);
                context.Response.Body = originalBodyStream;
            }
            finally
            {
                if (lockAcquired)
                    await cache.UnlockAsync(lockKey);
            }
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Idempotency check failed, proceeding without idempotency");
            await _next(context);
        }
    }

    private static async Task<IdempotencyEntry?> WaitForCachedResponse(ICacheService cache, string cacheKey, TimeSpan timeout)
    {
        var deadline = DateTime.UtcNow + timeout;
        while (DateTime.UtcNow < deadline)
        {
            await Task.Delay(100);
            var result = await cache.GetAsync<IdempotencyEntry>(cacheKey);
            if (result is not null)
                return result;
        }
        return null;
    }

    private sealed class IdempotencyEntry
    {
        public int StatusCode { get; set; }
        public string? ContentType { get; set; }
        public string? Body { get; set; }
        public Dictionary<string, string> Headers { get; set; } = new();
    }
}
