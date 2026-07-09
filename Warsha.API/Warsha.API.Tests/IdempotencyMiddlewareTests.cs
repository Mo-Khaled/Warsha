using System.Net;
using System.Security.Claims;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.Caching.StackExchangeRedis;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using StackExchange.Redis;
using Warsha.API.API.Middleware;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Services;
using Xunit;

namespace Warsha.API.Tests;

public class IdempotencyMiddlewareTests : IAsyncLifetime
{
    private const string RailwayRedisUrl = "redis://default:NejaGGwVLJKsZjcJwRVrFynkGviMijgd@acela.proxy.rlwy.net:40056";
    private IHost _host = null!;
    private HttpClient _client = null!;
    private IConnectionMultiplexer _redis = null!;
    private int _handlerCallCount;

    public async Task InitializeAsync()
    {
        var connString = ConvertRedisUrl(RailwayRedisUrl);
        _redis = await ConnectionMultiplexer.ConnectAsync(connString);

        _host = await new HostBuilder()
            .ConfigureWebHost(webBuilder =>
            {
                webBuilder.UseTestServer();
                webBuilder.ConfigureServices(services =>
                {
                    services.AddLogging(b => b.AddConsole());
                    var options = Options.Create(new RedisCacheOptions
                    {
                        Configuration = connString,
                        InstanceName = "IdempTest:"
                    });
                    services.AddSingleton(typeof(Microsoft.Extensions.Caching.Distributed.IDistributedCache),
                        _ => new RedisCache(options));
                    services.AddSingleton<IConnectionMultiplexer>(_redis);
                    services.AddSingleton<ICacheService, RedisCacheService>();
                });
                webBuilder.Configure(app =>
                {
                    app.Use(async (context, next) =>
                    {
                        var identity = new ClaimsIdentity(new[]
                        {
                            new Claim("user_id", "test-user-1")
                        }, "test");
                        context.User = new ClaimsPrincipal(identity);
                        await next();
                    });
                    app.UseMiddleware<IdempotencyMiddleware>();
                    app.Run(async context =>
                    {
                        Interlocked.Increment(ref _handlerCallCount);
                        context.Response.StatusCode = 200;
                        context.Response.ContentType = "application/json";
                        await context.Response.WriteAsync(
                            JsonSerializer.Serialize(new { message = "created", id = Guid.NewGuid() }));
                    });
                });
            })
            .StartAsync();

        _client = _host.GetTestClient();
    }

    public async Task DisposeAsync()
    {
        try
        {
            var server = _redis.GetServers().First();
            var keys = server.Keys(pattern: "IdempTest:idempotency:*").ToArray();
            var lockKeys = server.Keys(pattern: "IdempTest:lock:*").ToArray();
            var allKeys = keys.Concat(lockKeys).ToArray();
            if (allKeys.Length > 0)
                await _redis.GetDatabase().KeyDeleteAsync(allKeys);
        }
        catch (RedisException)
        {
            // Best-effort cleanup of ephemeral test keys against a remote Redis instance;
            // a transient network/timeout here must not fail a test that already passed.
        }

        _client.Dispose();
        await _host.StopAsync();
        _host.Dispose();
        _redis.Dispose();
    }

    [Fact]
    public async Task POST_WithoutIdempotencyKey_PassesThrough()
    {
        _handlerCallCount = 0;

        var response = await _client.PostAsync("/api/test",
            new StringContent("{}", Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(1, _handlerCallCount);
    }

    [Fact]
    public async Task POST_WithIdempotencyKey_FirstCall_ExecutesHandler()
    {
        _handlerCallCount = 0;
        var key = Guid.NewGuid().ToString();

        var request = new HttpRequestMessage(HttpMethod.Post, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        request.Headers.Add("Idempotency-Key", key);

        var response = await _client.SendAsync(request);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(1, _handlerCallCount);
        var body = await response.Content.ReadAsStringAsync();
        Assert.Contains("created", body);
    }

    [Fact]
    public async Task POST_WithSameIdempotencyKey_SecondCall_ReturnsCachedResponse()
    {
        _handlerCallCount = 0;
        var key = Guid.NewGuid().ToString();

        var request1 = new HttpRequestMessage(HttpMethod.Post, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        request1.Headers.Add("Idempotency-Key", key);
        var response1 = await _client.SendAsync(request1);
        var body1 = await response1.Content.ReadAsStringAsync();

        var request2 = new HttpRequestMessage(HttpMethod.Post, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        request2.Headers.Add("Idempotency-Key", key);
        var response2 = await _client.SendAsync(request2);
        var body2 = await response2.Content.ReadAsStringAsync();

        Assert.Equal(HttpStatusCode.OK, response2.StatusCode);
        Assert.Equal(1, _handlerCallCount);
        Assert.Equal(body1, body2);
    }

    [Fact]
    public async Task POST_WithDifferentIdempotencyKeys_BothExecuteHandler()
    {
        _handlerCallCount = 0;

        var request1 = new HttpRequestMessage(HttpMethod.Post, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        request1.Headers.Add("Idempotency-Key", Guid.NewGuid().ToString());
        await _client.SendAsync(request1);

        var request2 = new HttpRequestMessage(HttpMethod.Post, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        request2.Headers.Add("Idempotency-Key", Guid.NewGuid().ToString());
        await _client.SendAsync(request2);

        Assert.Equal(2, _handlerCallCount);
    }

    [Fact]
    public async Task GET_Request_IgnoresIdempotencyKey()
    {
        _handlerCallCount = 0;
        var key = Guid.NewGuid().ToString();

        var request1 = new HttpRequestMessage(HttpMethod.Get, "/api/test");
        request1.Headers.Add("Idempotency-Key", key);
        await _client.SendAsync(request1);

        var request2 = new HttpRequestMessage(HttpMethod.Get, "/api/test");
        request2.Headers.Add("Idempotency-Key", key);
        await _client.SendAsync(request2);

        Assert.Equal(2, _handlerCallCount);
    }

    [Fact]
    public async Task PUT_WithIdempotencyKey_WorksLikePOST()
    {
        _handlerCallCount = 0;
        var key = Guid.NewGuid().ToString();

        var request1 = new HttpRequestMessage(HttpMethod.Put, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        request1.Headers.Add("Idempotency-Key", key);
        await _client.SendAsync(request1);

        var request2 = new HttpRequestMessage(HttpMethod.Put, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        request2.Headers.Add("Idempotency-Key", key);
        await _client.SendAsync(request2);

        Assert.Equal(1, _handlerCallCount);
    }

    [Fact]
    public async Task IdempotencyKey_IsScopedPerUser()
    {
        var key = Guid.NewGuid().ToString();

        using var host2 = await new HostBuilder()
            .ConfigureWebHost(webBuilder =>
            {
                webBuilder.UseTestServer();
                webBuilder.ConfigureServices(services =>
                {
                    services.AddLogging(b => b.AddConsole());
                    var connString = ConvertRedisUrl(RailwayRedisUrl);
                    var options = Options.Create(new RedisCacheOptions
                    {
                        Configuration = connString,
                        InstanceName = "IdempTest:"
                    });
                    services.AddSingleton(typeof(Microsoft.Extensions.Caching.Distributed.IDistributedCache),
                        _ => new RedisCache(options));
                    services.AddSingleton<IConnectionMultiplexer>(_redis);
                    services.AddSingleton<ICacheService, RedisCacheService>();
                });
                webBuilder.Configure(app =>
                {
                    app.Use(async (context, next) =>
                    {
                        var identity = new ClaimsIdentity(new[]
                        {
                            new Claim("user_id", "test-user-2")
                        }, "test");
                        context.User = new ClaimsPrincipal(identity);
                        await next();
                    });
                    app.UseMiddleware<IdempotencyMiddleware>();
                    app.Run(async context =>
                    {
                        context.Response.StatusCode = 200;
                        context.Response.ContentType = "application/json";
                        await context.Response.WriteAsync(
                            JsonSerializer.Serialize(new { message = "created", user = "user-2" }));
                    });
                });
            })
            .StartAsync();

        // User 1 sends request
        var req1 = new HttpRequestMessage(HttpMethod.Post, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        req1.Headers.Add("Idempotency-Key", key);
        var res1 = await _client.SendAsync(req1);
        var body1 = await res1.Content.ReadAsStringAsync();

        // User 2 sends request with SAME idempotency key
        var client2 = host2.GetTestClient();
        var req2 = new HttpRequestMessage(HttpMethod.Post, "/api/test")
        {
            Content = new StringContent("{}", Encoding.UTF8, "application/json")
        };
        req2.Headers.Add("Idempotency-Key", key);
        var res2 = await client2.SendAsync(req2);
        var body2 = await res2.Content.ReadAsStringAsync();

        // Responses should be DIFFERENT because keys are scoped per user
        Assert.NotEqual(body1, body2);
        Assert.Contains("user-2", body2);
    }

    private static string ConvertRedisUrl(string url)
    {
        var uri = new Uri(url);
        var password = uri.UserInfo.Contains(':') ? uri.UserInfo.Split(':')[1] : uri.UserInfo;
        // Higher timeouts than the 5s default: this connects to a remote Railway-hosted
        // Redis over the network, where round-trip latency alone can exceed 5s.
        return $"{uri.Host}:{uri.Port},password={password},abortConnect=false,connectTimeout=15000,syncTimeout=15000";
    }
}
