using System.Security.Cryptography;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Infrastructure.Services;

public sealed class VehiclePhotoService : IVehiclePhotoService
{
    private const long MaxPhotoBytes = 5 * 1024 * 1024;
    private const string VehicleEntityType = "Vehicle";
    private const string VehiclePhotoPurpose = "VehiclePhoto";
    private static readonly Dictionary<string, string> ContentTypesByExtension = new(StringComparer.OrdinalIgnoreCase)
    {
        [".jpg"] = "image/jpeg", [".jpeg"] = "image/jpeg", [".png"] = "image/png", [".webp"] = "image/webp"
    };

    private readonly WarshaDbContext _context;
    private readonly IStorageService _storage;
    private readonly IHttpContextAccessor _httpContextAccessor;
    private readonly ILogger<VehiclePhotoService> _logger;

    public VehiclePhotoService(WarshaDbContext context, IStorageService storage, IHttpContextAccessor httpContextAccessor, ILogger<VehiclePhotoService> logger)
    {
        _context = context;
        _storage = storage;
        _httpContextAccessor = httpContextAccessor;
        _logger = logger;
    }

    public async Task UploadAsync(Guid vehicleId, Guid actorUserId, VehiclePhotoAccessScope accessScope, VehiclePhotoUpload upload, CancellationToken cancellationToken = default)
    {
        var vehicle = await GetAuthorizedVehicleAsync(vehicleId, actorUserId, accessScope, cancellationToken);
        var contentType = ValidateAndGetContentType(upload);
        var extension = Path.GetExtension(upload.FileName).ToLowerInvariant();
        var storageKey = await _storage.UploadFileAsync(new FileUploadRequest(
            $"vehicles/{vehicle.OwnerId:N}/{vehicle.Id:N}", $"{Guid.NewGuid():N}{extension}", upload.Content, contentType), cancellationToken);
        var previousAssets = await VehiclePhotoAssets(vehicle.Id).ToListAsync(cancellationToken);
        var newAsset = new MediaAsset
        {
            Id = Guid.NewGuid(), OwnerId = vehicle.OwnerId, VehicleId = vehicle.Id,
            RelatedEntityType = VehicleEntityType, RelatedEntityId = vehicle.Id, Purpose = VehiclePhotoPurpose,
            OriginalFileName = Path.GetFileName(upload.FileName), StorageKey = storageKey, ContentType = contentType,
            ByteSize = upload.Length, AccessToken = Convert.ToHexString(RandomNumberGenerator.GetBytes(32)).ToLowerInvariant(), IsPrimary = true
        };

        try
        {
            _context.MediaAssets.Add(newAsset);
            _context.MediaAssets.RemoveRange(previousAssets);
            vehicle.ImageUrl = BuildMediaUrl(newAsset);
            await _context.SaveChangesAsync(cancellationToken);
        }
        catch
        {
            await DeleteStorageQuietlyAsync(storageKey, cancellationToken);
            throw;
        }

        foreach (var asset in previousAssets)
            await DeleteStorageQuietlyAsync(asset.StorageKey, cancellationToken);
    }

    public async Task DeleteAsync(Guid vehicleId, Guid actorUserId, VehiclePhotoAccessScope accessScope, CancellationToken cancellationToken = default)
    {
        var vehicle = await GetAuthorizedVehicleAsync(vehicleId, actorUserId, accessScope, cancellationToken);
        var assets = await VehiclePhotoAssets(vehicle.Id).ToListAsync(cancellationToken);
        vehicle.ImageUrl = null;
        _context.MediaAssets.RemoveRange(assets);
        await _context.SaveChangesAsync(cancellationToken);
        foreach (var asset in assets)
            await DeleteStorageQuietlyAsync(asset.StorageKey, cancellationToken);
    }

    private async Task<Vehicle> GetAuthorizedVehicleAsync(Guid vehicleId, Guid actorUserId, VehiclePhotoAccessScope accessScope, CancellationToken cancellationToken)
    {
        var vehicle = await _context.Vehicles.FirstOrDefaultAsync(v => v.Id == vehicleId, cancellationToken)
            ?? throw new KeyNotFoundException("Vehicle not found.");
        if (accessScope == VehiclePhotoAccessScope.Owner && vehicle.OwnerId != actorUserId)
            throw new UnauthorizedAccessException("Access denied.");
        return vehicle;
    }

    private IQueryable<MediaAsset> VehiclePhotoAssets(Guid vehicleId) => _context.MediaAssets.Where(a =>
        a.VehicleId == vehicleId && a.RelatedEntityType == VehicleEntityType && a.Purpose == VehiclePhotoPurpose);

    private static string ValidateAndGetContentType(VehiclePhotoUpload upload)
    {
        if (upload.Length <= 0) throw new InvalidOperationException("A photo file is required.");
        if (upload.Length > MaxPhotoBytes) throw new InvalidOperationException("Vehicle photo must be 5 MB or smaller.");
        var extension = Path.GetExtension(upload.FileName);
        if (string.IsNullOrWhiteSpace(extension) || !ContentTypesByExtension.TryGetValue(extension, out var contentType))
            throw new InvalidOperationException("Vehicle photo extension must be .jpg, .jpeg, .png, or .webp.");
        return contentType;
    }

    private string BuildMediaUrl(MediaAsset asset)
    {
        var request = _httpContextAccessor.HttpContext?.Request
            ?? throw new InvalidOperationException("An active HTTP request is required to create a media URL.");
        return $"{request.Scheme}://{request.Host}{request.PathBase}/api/Media/{asset.Id}?token={asset.AccessToken}";
    }

    private async Task DeleteStorageQuietlyAsync(string storageKey, CancellationToken cancellationToken)
    {
        try { await _storage.DeleteFileAsync(storageKey, cancellationToken); }
        catch (Exception exception) { _logger.LogWarning(exception, "Could not remove vehicle photo storage object {StorageKey}", storageKey); }
    }
}
