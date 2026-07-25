using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.API.Controllers;
using Warsha.API.Application.DTOs.Admin;
using Warsha.API.Application.DTOs.Lookup;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Tests;

public class AdminLookupRealtimeTests
{
    [Fact]
    public async Task CreateBrand_RemovesLookupCacheAndBroadcastsLookupChanged()
    {
        using var context = CreateContext();
        var cache = new RecordingCacheService();
        var notifier = new RecordingLookupChangeNotifier();
        var controller = CreateController(context, cache, notifier);

        await controller.CreateBrand(new LookupRequest { Name = "Tesla" });

        var brand = await context.VehicleBrands.SingleAsync();
        Assert.Contains("lookup:brands", cache.RemovedKeys);
        var change = Assert.Single(notifier.Changes);
        Assert.Equal("brands", change.Type);
        Assert.Equal("created", change.Action);
        Assert.Equal(brand.Id, change.EntityId);
        Assert.Null(change.ParentId);
    }

    [Fact]
    public async Task CreateModel_BroadcastsParentBrandId()
    {
        using var context = CreateContext();
        var brand = new VehicleBrand { Name = "BMW" };
        context.VehicleBrands.Add(brand);
        await context.SaveChangesAsync();

        var notifier = new RecordingLookupChangeNotifier();
        var controller = CreateController(context, new RecordingCacheService(), notifier);

        await controller.CreateModel(brand.Id, new LookupRequest { Name = "M3" });

        var model = await context.VehicleModels.SingleAsync();
        var change = Assert.Single(notifier.Changes);
        Assert.Equal("models", change.Type);
        Assert.Equal("created", change.Action);
        Assert.Equal(model.Id, change.EntityId);
        Assert.Equal(brand.Id, change.ParentId);
    }

    [Fact]
    public async Task CreateBrand_WhenDuplicate_DoesNotBroadcast()
    {
        using var context = CreateContext();
        context.VehicleBrands.Add(new VehicleBrand { Name = "Porsche" });
        await context.SaveChangesAsync();

        var notifier = new RecordingLookupChangeNotifier();
        var controller = CreateController(context, new RecordingCacheService(), notifier);

        await Assert.ThrowsAsync<InvalidOperationException>(
            () => controller.CreateBrand(new LookupRequest { Name = "Porsche" }));

        Assert.Empty(notifier.Changes);
    }

    [Fact]
    public async Task CreateColor_PersistsArabicNameAndBroadcastsLookupChange()
    {
        using var context = CreateContext();
        var cache = new RecordingCacheService();
        var notifier = new RecordingLookupChangeNotifier();
        var controller = CreateController(context, cache, notifier);

        await controller.CreateColor(new LookupRequest
        {
            Name = "Dark Green",
            NameAr = "أخضر داكن",
            HexValue = "#006400"
        });

        var color = await context.VehicleColors.SingleAsync();
        Assert.Equal("أخضر داكن", color.NameAr);
        Assert.Contains("lookup:colors", cache.RemovedKeys);
        var change = Assert.Single(notifier.Changes);
        Assert.Equal("colors", change.Type);
        Assert.Equal("created", change.Action);
        Assert.Equal(color.Id, change.EntityId);
    }

    [Fact]
    public async Task GetColors_ReturnsArabicName()
    {
        using var context = CreateContext();
        context.VehicleColors.Add(new VehicleColor
        {
            Name = "Dark Green",
            NameAr = "أخضر داكن",
            HexValue = "#006400"
        });
        await context.SaveChangesAsync();

        var result = await new LookupController(context, new RecordingCacheService())
            .GetColors();

        var response = Assert.IsType<OkObjectResult>(result.Result);
        var colors = Assert.IsAssignableFrom<List<LookupDto>>(response.Value);
        Assert.Equal("أخضر داكن", Assert.Single(colors).NameAr);
    }

    private static AdminLookupController CreateController(
        WarshaDbContext context,
        ICacheService cache,
        ILookupChangeNotifier notifier)
    {
        return new AdminLookupController(
            context,
            cache,
            notifier,
            new TestCurrentUserService(),
            new TestStorageService())
        {
            ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext()
            }
        };
    }

    private static WarshaDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<WarshaDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options;

        return new WarshaDbContext(options);
    }

    private sealed class RecordingLookupChangeNotifier : ILookupChangeNotifier
    {
        public List<LookupChangedEvent> Changes { get; } = [];

        public Task NotifyLookupChangedAsync(
            LookupChangedEvent change,
            CancellationToken cancellationToken = default)
        {
            Changes.Add(change);
            return Task.CompletedTask;
        }
    }

    private sealed class TestCurrentUserService : ICurrentUserService
    {
        public Guid UserId { get; } = Guid.NewGuid();
        public string Role => "ADMIN";
        public string Email => "admin@warsha.test";
    }

    private sealed class TestStorageService : IStorageService
    {
        public Task<string> UploadFileAsync(FileUploadRequest request, CancellationToken cancellationToken = default) =>
            Task.FromResult(request.FileName);

        public Task<Stream> OpenReadAsync(string filePath, CancellationToken cancellationToken = default) =>
            Task.FromResult<Stream>(new MemoryStream());

        public Task DeleteFileAsync(string filePath, CancellationToken cancellationToken = default) => Task.CompletedTask;

        public string GetFileUrl(string filePath) => filePath;
    }

    private sealed class RecordingCacheService : ICacheService
    {
        public List<string> RemovedKeys { get; } = [];

        public Task<T?> GetAsync<T>(string key, CancellationToken ct = default) =>
            Task.FromResult<T?>(default);

        public Task SetAsync<T>(
            string key,
            T value,
            TimeSpan? expiration = null,
            CancellationToken ct = default) => Task.CompletedTask;

        public Task RemoveAsync(string key, CancellationToken ct = default)
        {
            RemovedKeys.Add(key);
            return Task.CompletedTask;
        }

        public Task RemoveByPrefixAsync(string prefix, CancellationToken ct = default) =>
            Task.CompletedTask;

        public Task TrackKeyAsync(
            string setKey,
            string key,
            TimeSpan? expiration = null,
            CancellationToken ct = default) => Task.CompletedTask;

        public Task RemoveTrackedAsync(string setKey, CancellationToken ct = default) =>
            Task.CompletedTask;

        public async Task<T?> GetOrSetAsync<T>(
            string key,
            Func<Task<T>> factory,
            TimeSpan? expiration = null,
            CancellationToken ct = default) => await factory();

        public Task<bool> LockAsync(string key, TimeSpan expiry) =>
            Task.FromResult(true);

        public Task UnlockAsync(string key) => Task.CompletedTask;
    }
}
