using System.Security.Cryptography;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Infrastructure.Services;

public sealed class UserProfilePhotoService : IUserProfilePhotoService
{
    private const long MaxPhotoBytes = 5 * 1024 * 1024;
    private const string UserEntityType = "User";
    private const string ProfilePhotoPurpose = "ProfilePhoto";
    private static readonly Dictionary<string, string> ContentTypesByExtension = new(StringComparer.OrdinalIgnoreCase)
    {
        [".jpg"] = "image/jpeg", [".jpeg"] = "image/jpeg", [".png"] = "image/png", [".webp"] = "image/webp"
    };

    private readonly WarshaDbContext _context;
    private readonly IStorageService _storage;
    private readonly IHttpContextAccessor _httpContextAccessor;
    private readonly ILogger<UserProfilePhotoService> _logger;

    public UserProfilePhotoService(WarshaDbContext context, IStorageService storage, IHttpContextAccessor httpContextAccessor, ILogger<UserProfilePhotoService> logger)
    {
        _context = context;
        _storage = storage;
        _httpContextAccessor = httpContextAccessor;
        _logger = logger;
    }

    public async Task UploadAsync(Guid userId, UserProfilePhotoUpload upload, CancellationToken cancellationToken = default)
    {
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Id == userId, cancellationToken)
            ?? throw new KeyNotFoundException("User not found.");
        var contentType = ValidateAndGetContentType(upload);
        var extension = Path.GetExtension(upload.FileName).ToLowerInvariant();
        var storageKey = await _storage.UploadFileAsync(new FileUploadRequest(
            $"users/{user.Id:N}", $"{Guid.NewGuid():N}{extension}", upload.Content, contentType), cancellationToken);
        var previousAssets = await ProfilePhotoAssets(user.Id).ToListAsync(cancellationToken);
        var newAsset = new MediaAsset
        {
            Id = Guid.NewGuid(), OwnerId = user.Id,
            RelatedEntityType = UserEntityType, RelatedEntityId = user.Id, Purpose = ProfilePhotoPurpose,
            OriginalFileName = Path.GetFileName(upload.FileName), StorageKey = storageKey, ContentType = contentType,
            ByteSize = upload.Length, AccessToken = Convert.ToHexString(RandomNumberGenerator.GetBytes(32)).ToLowerInvariant(), IsPrimary = true
        };

        try
        {
            _context.MediaAssets.Add(newAsset);
            _context.MediaAssets.RemoveRange(previousAssets);
            user.ProfileImage = BuildMediaUrl(newAsset);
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

    private IQueryable<MediaAsset> ProfilePhotoAssets(Guid userId) => _context.MediaAssets.Where(a =>
        a.OwnerId == userId && a.RelatedEntityType == UserEntityType && a.Purpose == ProfilePhotoPurpose);

    private static string ValidateAndGetContentType(UserProfilePhotoUpload upload)
    {
        if (upload.Length <= 0) throw new InvalidOperationException("A photo file is required.");
        if (upload.Length > MaxPhotoBytes) throw new InvalidOperationException("Profile photo must be 5 MB or smaller.");
        var extension = Path.GetExtension(upload.FileName);
        if (string.IsNullOrWhiteSpace(extension) || !ContentTypesByExtension.TryGetValue(extension, out var contentType))
            throw new InvalidOperationException("Profile photo extension must be .jpg, .jpeg, .png, or .webp.");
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
        catch (Exception exception) { _logger.LogWarning(exception, "Could not remove profile photo storage object {StorageKey}", storageKey); }
    }
}
