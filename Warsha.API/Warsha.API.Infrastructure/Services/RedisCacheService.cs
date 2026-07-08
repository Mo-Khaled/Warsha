using System.Text.Json;
using Microsoft.Extensions.Caching.Distributed;
using Microsoft.Extensions.Caching.StackExchangeRedis;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using StackExchange.Redis;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class RedisCacheService : ICacheService
{
    private readonly IDistributedCache _cache;
    private readonly IConnectionMultiplexer _redis;
    private readonly ILogger<RedisCacheService> _logger;
    private readonly string _instanceName;
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase
    };

    public RedisCacheService(
        IDistributedCache cache,
        IConnectionMultiplexer redis,
        ILogger<RedisCacheService> logger,
        IOptions<RedisCacheOptions> options)
    {
        _cache = cache;
        _redis = redis;
        _logger = logger;
        _instanceName = options.Value.InstanceName ?? string.Empty;
    }

    public async Task<T?> GetAsync<T>(string key, CancellationToken ct = default)
    {
        try
        {
            var data = await _cache.GetStringAsync(key, ct);
            if (data is null)
            {
                _logger.LogDebug("Cache MISS: {Key}", key);
                return default;
            }
            _logger.LogDebug("Cache HIT: {Key}", key);
            return JsonSerializer.Deserialize<T>(data, JsonOptions);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis GET failed for key {Key}, falling back to source", key);
            return default;
        }
    }

    public async Task SetAsync<T>(string key, T value, TimeSpan? expiration = null, CancellationToken ct = default)
    {
        try
        {
            var options = new DistributedCacheEntryOptions
            {
                AbsoluteExpirationRelativeToNow = expiration ?? TimeSpan.FromMinutes(5)
            };
            var json = JsonSerializer.Serialize(value, JsonOptions);
            await _cache.SetStringAsync(key, json, options, ct);
            _logger.LogDebug("Cache SET: {Key} (TTL: {Expiration})", key, expiration ?? TimeSpan.FromMinutes(5));
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis SET failed for key {Key}", key);
        }
    }

    public async Task RemoveAsync(string key, CancellationToken ct = default)
    {
        try
        {
            await _cache.RemoveAsync(key, ct);
            _logger.LogDebug("Cache REMOVE: {Key}", key);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis REMOVE failed for key {Key}", key);
        }
    }

    public async Task RemoveByPrefixAsync(string prefix, CancellationToken ct = default)
    {
        try
        {
            var db = _redis.GetDatabase();
            var pattern = $"{_instanceName}{prefix}*";
            foreach (var server in _redis.GetServers())
            {
                if (server.IsConnected)
                {
                    var keys = server.Keys(pattern: pattern).ToArray();
                    if (keys.Length > 0)
                        await db.KeyDeleteAsync(keys);
                }
            }
            _logger.LogDebug("Cache REMOVE by prefix: {Pattern}", pattern);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis REMOVE by prefix failed for {Prefix}*", prefix);
        }
    }

    public async Task<T?> GetOrSetAsync<T>(string key, Func<Task<T>> factory, TimeSpan? expiration = null, CancellationToken ct = default)
    {
        var cached = await GetAsync<T>(key, ct);
        if (cached is not null)
            return cached;

        var value = await factory();
        await SetAsync(key, value, expiration, ct);
        return value;
    }

    public async Task TrackKeyAsync(string setKey, string key, TimeSpan? expiration = null, CancellationToken ct = default)
    {
        try
        {
            var db = _redis.GetDatabase();
            var rawSetKey = $"{_instanceName}{setKey}";
            await db.SetAddAsync(rawSetKey, key);
            if (expiration.HasValue)
                await db.KeyExpireAsync(rawSetKey, expiration.Value);
            _logger.LogDebug("Cache TRACK: {SetKey} += {Key}", setKey, key);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis TRACK failed for set {SetKey} key {Key}", setKey, key);
        }
    }

    public async Task RemoveTrackedAsync(string setKey, CancellationToken ct = default)
    {
        try
        {
            var db = _redis.GetDatabase();
            var rawSetKey = $"{_instanceName}{setKey}";
            var members = await db.SetMembersAsync(rawSetKey);
            foreach (var member in members)
                await RemoveAsync(member.ToString(), ct);
            await db.KeyDeleteAsync(rawSetKey);
            _logger.LogDebug("Cache REMOVE tracked: {SetKey} ({Count} keys)", setKey, members.Length);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis REMOVE tracked failed for set {SetKey}", setKey);
        }
    }

    public async Task<bool> LockAsync(string key, TimeSpan expiry)
    {
        try
        {
            var db = _redis.GetDatabase();
            return await db.StringSetAsync(key, "locked", expiry, When.NotExists);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis LOCK failed for key {Key}", key);
            return false;
        }
    }

    public async Task UnlockAsync(string key)
    {
        try
        {
            var db = _redis.GetDatabase();
            await db.KeyDeleteAsync(key);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Redis UNLOCK failed for key {Key}", key);
        }
    }
}
