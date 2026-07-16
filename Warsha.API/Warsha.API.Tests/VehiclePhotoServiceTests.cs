using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging.Abstractions;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.Tests;

public class VehiclePhotoServiceTests
{
    [Fact]
    public async Task UploadAsync_ReplacesExistingPhotoAndRetainsOnlyTheNewAsset()
    {
        await using var context = CreateContext();
        var ownerId = Guid.NewGuid();
        var vehicle = new Vehicle { Id = Guid.NewGuid(), OwnerId = ownerId };
        context.Vehicles.Add(vehicle);
        await context.SaveChangesAsync();
        var storage = new TestStorageService();
        var service = CreateService(context, storage);

        await service.UploadAsync(vehicle.Id, ownerId, VehiclePhotoAccessScope.Owner, Upload("first.jpg"));
        var firstKey = Assert.Single(context.MediaAssets).StorageKey;

        await service.UploadAsync(vehicle.Id, ownerId, VehiclePhotoAccessScope.Owner, Upload("second.png"));

        var asset = Assert.Single(context.MediaAssets);
        Assert.EndsWith(".png", asset.StorageKey);
        Assert.Contains($"/api/Media/{asset.Id}?token={asset.AccessToken}", vehicle.ImageUrl);
        Assert.Contains(firstKey, storage.DeletedKeys);
    }

    [Fact]
    public async Task DeleteAsync_ClearsVehicleImageAndDeletesStoredAsset()
    {
        await using var context = CreateContext();
        var ownerId = Guid.NewGuid();
        var vehicle = new Vehicle { Id = Guid.NewGuid(), OwnerId = ownerId };
        context.Vehicles.Add(vehicle);
        await context.SaveChangesAsync();
        var storage = new TestStorageService();
        var service = CreateService(context, storage);
        await service.UploadAsync(vehicle.Id, ownerId, VehiclePhotoAccessScope.Owner, Upload("vehicle.webp"));
        var storageKey = Assert.Single(context.MediaAssets).StorageKey;

        await service.DeleteAsync(vehicle.Id, ownerId, VehiclePhotoAccessScope.Owner);

        Assert.Null(vehicle.ImageUrl);
        Assert.Empty(context.MediaAssets);
        Assert.Contains(storageKey, storage.DeletedKeys);
    }

    [Fact]
    public async Task UploadAsync_RejectsAnotherCustomerVehicle()
    {
        await using var context = CreateContext();
        var vehicle = new Vehicle { Id = Guid.NewGuid(), OwnerId = Guid.NewGuid() };
        context.Vehicles.Add(vehicle);
        await context.SaveChangesAsync();

        await Assert.ThrowsAsync<UnauthorizedAccessException>(() =>
            CreateService(context, new TestStorageService())
                .UploadAsync(vehicle.Id, Guid.NewGuid(), VehiclePhotoAccessScope.Owner, Upload("vehicle.jpg")));
    }

    [Fact]
    public async Task UploadAsync_AllowsAnAdministratorToReplaceAnyVehiclePhoto()
    {
        await using var context = CreateContext();
        var vehicle = new Vehicle { Id = Guid.NewGuid(), OwnerId = Guid.NewGuid() };
        context.Vehicles.Add(vehicle);
        await context.SaveChangesAsync();

        await CreateService(context, new TestStorageService()).UploadAsync(
            vehicle.Id,
            Guid.NewGuid(),
            VehiclePhotoAccessScope.AnyVehicle,
            Upload("vehicle.jpg"));

        Assert.NotNull(vehicle.ImageUrl);
    }

    [Theory]
    [InlineData("vehicle.gif", 3)]
    [InlineData("vehicle.jpg", 5 * 1024 * 1024 + 1)]
    public async Task UploadAsync_RejectsUnsupportedOrOversizedFiles(string fileName, long fileLength)
    {
        await using var context = CreateContext();
        var ownerId = Guid.NewGuid();
        var vehicle = new Vehicle { Id = Guid.NewGuid(), OwnerId = ownerId };
        context.Vehicles.Add(vehicle);
        await context.SaveChangesAsync();

        await Assert.ThrowsAsync<InvalidOperationException>(() =>
            CreateService(context, new TestStorageService()).UploadAsync(
                vehicle.Id,
                ownerId,
                VehiclePhotoAccessScope.Owner,
                new VehiclePhotoUpload(fileName, fileLength, new MemoryStream([1, 2, 3]))));
    }

    private static VehiclePhotoUpload Upload(string fileName) =>
        new(fileName, 3, new MemoryStream([1, 2, 3]));

    private static VehiclePhotoService CreateService(WarshaDbContext context, TestStorageService storage)
    {
        var httpContext = new DefaultHttpContext();
        httpContext.Request.Scheme = "https";
        httpContext.Request.Host = new HostString("api.warsha.test");
        return new VehiclePhotoService(
            context,
            storage,
            new HttpContextAccessor { HttpContext = httpContext },
            NullLogger<VehiclePhotoService>.Instance);
    }

    private static WarshaDbContext CreateContext() => new(
        new DbContextOptionsBuilder<WarshaDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options);

    private sealed class TestStorageService : IStorageService
    {
        private int _counter;
        public List<string> DeletedKeys { get; } = [];

        public Task<string> UploadFileAsync(FileUploadRequest request, CancellationToken cancellationToken = default) =>
            Task.FromResult($"{request.Folder}/{++_counter}-{request.FileName}");

        public Task<Stream> OpenReadAsync(string filePath, CancellationToken cancellationToken = default) =>
            Task.FromResult<Stream>(new MemoryStream());

        public Task DeleteFileAsync(string filePath, CancellationToken cancellationToken = default)
        {
            DeletedKeys.Add(filePath);
            return Task.CompletedTask;
        }

        public string GetFileUrl(string filePath) => filePath;
    }
}
