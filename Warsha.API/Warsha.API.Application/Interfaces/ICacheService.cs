namespace Warsha.API.Application.Interfaces;

public interface ICacheService
{
    Task<T?> GetAsync<T>(string key, CancellationToken ct = default);
    Task SetAsync<T>(string key, T value, TimeSpan? expiration = null, CancellationToken ct = default);
    Task RemoveAsync(string key, CancellationToken ct = default);
    Task RemoveByPrefixAsync(string prefix, CancellationToken ct = default);
    Task<T?> GetOrSetAsync<T>(string key, Func<Task<T>> factory, TimeSpan? expiration = null, CancellationToken ct = default);
    Task TrackKeyAsync(string setKey, string key, TimeSpan? expiration = null, CancellationToken ct = default);
    Task RemoveTrackedAsync(string setKey, CancellationToken ct = default);
    Task<bool> LockAsync(string key, TimeSpan expiry);
    Task UnlockAsync(string key);
}
