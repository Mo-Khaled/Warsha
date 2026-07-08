using Microsoft.Extensions.Caching.StackExchangeRedis;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using StackExchange.Redis;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Services;
using Xunit;

namespace Warsha.API.Tests;

public class RedisCacheServiceTests : IAsyncLifetime
{
    private const string RailwayRedisUrl = "redis://default:NejaGGwVLJKsZjcJwRVrFynkGviMijgd@acela.proxy.rlwy.net:40056";
    private ICacheService _cache = null!;
    private IConnectionMultiplexer _redis = null!;

    public async Task InitializeAsync()
    {
        var connString = ConvertRedisUrl(RailwayRedisUrl);
        _redis = await ConnectionMultiplexer.ConnectAsync(connString);

        var options = Options.Create(new RedisCacheOptions
        {
            Configuration = connString,
            InstanceName = "Test:"
        });
        var distributedCache = new RedisCache(options);
        var logger = LoggerFactory.Create(b => b.AddConsole()).CreateLogger<RedisCacheService>();
        _cache = new RedisCacheService(distributedCache, _redis, logger, options);
    }

    public async Task DisposeAsync()
    {
        var server = _redis.GetServers().First();
        var keys = server.Keys(pattern: "Test:test:*").ToArray();
        if (keys.Length > 0)
            await _redis.GetDatabase().KeyDeleteAsync(keys);
        _redis.Dispose();
    }

    [Fact]
    public async Task SetAsync_And_GetAsync_RoundTrip()
    {
        var key = "test:roundtrip:" + Guid.NewGuid();
        var value = new TestDto { Name = "Warsha", Count = 42 };

        await _cache.SetAsync(key, value, TimeSpan.FromMinutes(1));
        var retrieved = await _cache.GetAsync<TestDto>(key);

        Assert.NotNull(retrieved);
        Assert.Equal("Warsha", retrieved!.Name);
        Assert.Equal(42, retrieved.Count);
    }

    [Fact]
    public async Task GetAsync_ReturnsNull_WhenKeyDoesNotExist()
    {
        var result = await _cache.GetAsync<TestDto>("test:nonexistent:" + Guid.NewGuid());
        Assert.Null(result);
    }

    [Fact]
    public async Task RemoveAsync_DeletesKey()
    {
        var key = "test:remove:" + Guid.NewGuid();
        await _cache.SetAsync(key, "hello", TimeSpan.FromMinutes(1));

        await _cache.RemoveAsync(key);

        var result = await _cache.GetAsync<string>(key);
        Assert.Null(result);
    }

    [Fact]
    public async Task RemoveByPrefixAsync_DeletesAllMatchingKeys()
    {
        var prefix = "test:prefix:" + Guid.NewGuid().ToString("N")[..8] + ":";
        await _cache.SetAsync(prefix + "a", "one", TimeSpan.FromMinutes(1));
        await _cache.SetAsync(prefix + "b", "two", TimeSpan.FromMinutes(1));
        await _cache.SetAsync(prefix + "c", "three", TimeSpan.FromMinutes(1));

        await _cache.RemoveByPrefixAsync(prefix);

        Assert.Null(await _cache.GetAsync<string>(prefix + "a"));
        Assert.Null(await _cache.GetAsync<string>(prefix + "b"));
        Assert.Null(await _cache.GetAsync<string>(prefix + "c"));
    }

    [Fact]
    public async Task TrackKeyAsync_And_RemoveTrackedAsync_DeletesAllTrackedKeys()
    {
        var setKey = "test:tracked:" + Guid.NewGuid().ToString("N")[..8] + ":keys";
        var keyA = "test:tracked:a:" + Guid.NewGuid();
        var keyB = "test:tracked:b:" + Guid.NewGuid();
        await _cache.SetAsync(keyA, "one", TimeSpan.FromMinutes(1));
        await _cache.SetAsync(keyB, "two", TimeSpan.FromMinutes(1));
        await _cache.TrackKeyAsync(setKey, keyA, TimeSpan.FromMinutes(1));
        await _cache.TrackKeyAsync(setKey, keyB, TimeSpan.FromMinutes(1));

        await _cache.RemoveTrackedAsync(setKey);

        Assert.Null(await _cache.GetAsync<string>(keyA));
        Assert.Null(await _cache.GetAsync<string>(keyB));
    }

    [Fact]
    public async Task SetAsync_Overwrites_ExistingValue()
    {
        var key = "test:overwrite:" + Guid.NewGuid();
        await _cache.SetAsync(key, "old", TimeSpan.FromMinutes(1));
        await _cache.SetAsync(key, "new", TimeSpan.FromMinutes(1));

        var result = await _cache.GetAsync<string>(key);
        Assert.Equal("new", result);
    }

    [Fact]
    public async Task SetAsync_ComplexObject_SerializesCorrectly()
    {
        var key = "test:complex:" + Guid.NewGuid();
        var value = new TestDto
        {
            Name = "Workshop Test",
            Count = 99,
            Tags = new List<string> { "oil-change", "brakes", "tires" }
        };

        await _cache.SetAsync(key, value, TimeSpan.FromMinutes(1));
        var retrieved = await _cache.GetAsync<TestDto>(key);

        Assert.NotNull(retrieved);
        Assert.Equal("Workshop Test", retrieved!.Name);
        Assert.Equal(3, retrieved.Tags!.Count);
        Assert.Contains("brakes", retrieved.Tags);
    }

    [Fact]
    public async Task GetOrSetAsync_ReturnsCached_WhenExists()
    {
        var key = "test:getorset:cached:" + Guid.NewGuid();
        await _cache.SetAsync(key, "existing", TimeSpan.FromMinutes(1));
        var factoryCalled = false;

        var result = await _cache.GetOrSetAsync(key, () =>
        {
            factoryCalled = true;
            return Task.FromResult("new-value");
        }, TimeSpan.FromMinutes(1));

        Assert.Equal("existing", result);
        Assert.False(factoryCalled);
    }

    [Fact]
    public async Task GetOrSetAsync_CallsFactory_WhenNotCached()
    {
        var key = "test:getorset:miss:" + Guid.NewGuid();

        var result = await _cache.GetOrSetAsync(key,
            () => Task.FromResult("from-factory"),
            TimeSpan.FromMinutes(1));

        Assert.Equal("from-factory", result);
        var cached = await _cache.GetAsync<string>(key);
        Assert.Equal("from-factory", cached);
    }

    [Fact]
    public async Task LockAsync_AcquiresLock_And_PreventsDuplicate()
    {
        var lockKey = "test:lock:" + Guid.NewGuid();

        var first = await _cache.LockAsync(lockKey, TimeSpan.FromSeconds(10));
        var second = await _cache.LockAsync(lockKey, TimeSpan.FromSeconds(10));

        Assert.True(first);
        Assert.False(second);

        await _cache.UnlockAsync(lockKey);
    }

    [Fact]
    public async Task UnlockAsync_ReleasesLock()
    {
        var lockKey = "test:lock:release:" + Guid.NewGuid();

        await _cache.LockAsync(lockKey, TimeSpan.FromSeconds(10));
        await _cache.UnlockAsync(lockKey);

        var reacquired = await _cache.LockAsync(lockKey, TimeSpan.FromSeconds(10));
        Assert.True(reacquired);

        await _cache.UnlockAsync(lockKey);
    }

    private static string ConvertRedisUrl(string url)
    {
        var uri = new Uri(url);
        var password = uri.UserInfo.Contains(':') ? uri.UserInfo.Split(':')[1] : uri.UserInfo;
        return $"{uri.Host}:{uri.Port},password={password},abortConnect=false";
    }

    private class TestDto
    {
        public string Name { get; set; } = "";
        public int Count { get; set; }
        public List<string>? Tags { get; set; }
    }
}
