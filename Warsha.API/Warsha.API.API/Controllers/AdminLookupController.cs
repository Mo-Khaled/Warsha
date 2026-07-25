using System.Security.Cryptography;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Admin;
using Warsha.API.Application.DTOs.Lookup;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

public class UploadModelPhotoRequest
{
    public IFormFile File { get; set; } = null!;
}

public class UploadBrandLogoRequest
{
    public IFormFile File { get; set; } = null!;
}

[ApiController]
[Route("api/Admin")]
[Authorize(Roles = "ADMIN")]
public class AdminLookupController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICacheService _cache;
    private readonly ILookupChangeNotifier _lookupChangeNotifier;
    private readonly ICurrentUserService _currentUser;
    private readonly IStorageService _storage;

    private static readonly string[] LookupCacheKeys =
    {
        "lookup:brands",
        "lookup:transmission-types",
        "lookup:colors",
        "lookup:service-categories",
        "lookup:services",
        "lookup:reminder-types"
    };

    // Content-type as reported by the browser/OS is unreliable (some
    // browser/OS combinations send an empty or generic value like
    // "application/octet-stream" for legitimate image files), so we
    // validate by extension only and derive the content-type to store
    // from that extension rather than trusting the client's claim.
    private static readonly Dictionary<string, string> ImageContentTypesByExtension =
        new(StringComparer.OrdinalIgnoreCase)
        {
            [".jpg"] = "image/jpeg",
            [".jpeg"] = "image/jpeg",
            [".png"] = "image/png",
            [".webp"] = "image/webp"
        };

    private const long MaxModelPhotoBytes = 5 * 1024 * 1024;
    private const string VehicleModelEntityType = "VehicleModel";
    private const string VehicleModelPhotoPurpose = "VehicleModelPhoto";

    private const long MaxBrandLogoBytes = 5 * 1024 * 1024;
    private const string VehicleBrandEntityType = "VehicleBrand";
    private const string VehicleBrandLogoPurpose = "BrandLogo";

    public AdminLookupController(
        WarshaDbContext context,
        ICacheService cache,
        ILookupChangeNotifier lookupChangeNotifier,
        ICurrentUserService currentUser,
        IStorageService storage)
    {
        _context = context;
        _cache = cache;
        _lookupChangeNotifier = lookupChangeNotifier;
        _currentUser = currentUser;
        _storage = storage;
    }

    private async Task InvalidateLookupCacheAsync(Guid? brandIdForModels = null)
    {
        foreach (var key in LookupCacheKeys)
            await _cache.RemoveAsync(key);

        if (brandIdForModels is Guid brandId)
            await _cache.RemoveAsync($"lookup:models:{brandId}");
    }

    // Brands

    [HttpGet("brands")]
    public async Task<IActionResult> ListBrands()
    {
        var items = await _context.VehicleBrands
            .OrderBy(b => b.Name == "Other" ? 1 : 0).ThenBy(b => b.Name)
            .Select(b => new { b.Id, b.Name, b.NameAr, b.LogoUrl }).ToListAsync();
        return Ok(items);
    }

    [HttpPost("brands")]
    public async Task<IActionResult> CreateBrand([FromBody] LookupRequest request)
    {
        if (await _context.VehicleBrands.AnyAsync(b => b.Name == request.Name))
            throw new InvalidOperationException("Brand already exists.");

        var brand = new VehicleBrand { Name = request.Name, NameAr = request.NameAr };
        _context.VehicleBrands.Add(brand);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Brands, LookupChangeActions.Created, brand.Id);
        return Ok(new { brand.Id, brand.Name, brand.NameAr });
    }

    [HttpPut("brands/{id}")]
    public async Task<IActionResult> UpdateBrand(Guid id, [FromBody] LookupRequest request)
    {
        var brand = await _context.VehicleBrands.FindAsync(id)
            ?? throw new KeyNotFoundException("Brand not found.");
        brand.Name = request.Name;
        brand.NameAr = request.NameAr;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Brands, LookupChangeActions.Updated, brand.Id);
        return NoContent();
    }

    [HttpDelete("brands/{id}")]
    public async Task<IActionResult> DeleteBrand(Guid id)
    {
        var brand = await _context.VehicleBrands.FindAsync(id)
            ?? throw new KeyNotFoundException("Brand not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.BrandId == id))
            throw new InvalidOperationException("Cannot delete brand with existing vehicles.");

        _context.VehicleBrands.Remove(brand);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Brands, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    [HttpPost("brands/{id}/logo")]
    [RequestSizeLimit(MaxBrandLogoBytes)]
    [Consumes("multipart/form-data")]
    public async Task<IActionResult> UploadBrandLogo(Guid id, [FromForm] UploadBrandLogoRequest request, CancellationToken cancellationToken)
    {
        var brand = await _context.VehicleBrands.FindAsync(new object[] { id }, cancellationToken)
            ?? throw new KeyNotFoundException("Brand not found.");

        var file = request.File;
        var contentType = ValidateBrandLogoAndGetContentType(file);

        await using var stream = file.OpenReadStream();
        var storageKey = await UploadBrandLogoAsync(brand, file, contentType, stream, cancellationToken);

        var mediaAsset = CreateBrandLogoAsset(brand, file, contentType, storageKey);
        _context.MediaAssets.Add(mediaAsset);
        brand.LogoUrl = BuildMediaUrl(mediaAsset);

        await _context.SaveChangesAsync(cancellationToken);
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Brands, LookupChangeActions.Updated, brand.Id);
        return Ok(new { brand.Id, brand.Name, brand.LogoUrl });
    }

    private static string ValidateBrandLogoAndGetContentType(IFormFile file)
    {
        if (file == null || file.Length == 0)
            throw new InvalidOperationException("A logo file is required.");

        if (file.Length > MaxBrandLogoBytes)
            throw new InvalidOperationException("Brand logo must be 5 MB or smaller.");

        var extension = Path.GetExtension(file.FileName);
        if (string.IsNullOrWhiteSpace(extension) ||
            !ImageContentTypesByExtension.TryGetValue(extension, out var contentType))
            throw new InvalidOperationException("Brand logo extension must be .jpg, .jpeg, .png, or .webp.");

        return contentType;
    }

    private async Task<string> UploadBrandLogoAsync(
        VehicleBrand brand,
        IFormFile file,
        string contentType,
        Stream stream,
        CancellationToken cancellationToken)
    {
        var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
        var storedFileName = $"{Guid.NewGuid():N}{extension}";
        var uploadRequest = new FileUploadRequest(
            Folder: $"brands/{brand.Id:N}",
            FileName: storedFileName,
            Content: stream,
            ContentType: contentType);

        return await _storage.UploadFileAsync(uploadRequest, cancellationToken);
    }

    private MediaAsset CreateBrandLogoAsset(VehicleBrand brand, IFormFile file, string contentType, string storageKey) => new()
    {
        Id = Guid.NewGuid(),
        OwnerId = _currentUser.UserId,
        RelatedEntityType = VehicleBrandEntityType,
        RelatedEntityId = brand.Id,
        Purpose = VehicleBrandLogoPurpose,
        OriginalFileName = Path.GetFileName(file.FileName),
        StorageKey = storageKey,
        ContentType = contentType,
        ByteSize = file.Length,
        AccessToken = CreateAccessToken(),
        IsPrimary = true
    };

    // Models

    [HttpGet("models/count")]
    public async Task<IActionResult> CountModels()
    {
        return Ok(new { count = await _context.VehicleModels.CountAsync() });
    }

    [HttpGet("brands/{brandId}/models")]
    public async Task<IActionResult> ListModels(Guid brandId)
    {
        var items = await _context.VehicleModels.Where(m => m.BrandId == brandId)
            .OrderBy(m => m.Name == "Other" ? 1 : 0).ThenBy(m => m.Name)
            .Select(m => new { m.Id, m.BrandId, m.Name, m.NameAr, m.ImageUrl }).ToListAsync();
        return Ok(items);
    }

    [HttpPost("brands/{brandId}/models")]
    public async Task<IActionResult> CreateModel(Guid brandId, [FromBody] LookupRequest request)
    {
        if (!await _context.VehicleBrands.AnyAsync(b => b.Id == brandId))
            throw new KeyNotFoundException("Brand not found.");

        if (await _context.VehicleModels.AnyAsync(m => m.BrandId == brandId && m.Name == request.Name))
            throw new InvalidOperationException("Model already exists for this brand.");

        var model = new VehicleModel { BrandId = brandId, Name = request.Name, NameAr = request.NameAr };
        _context.VehicleModels.Add(model);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync(brandId);
        await NotifyLookupChangedAsync(LookupChangeTypes.Models, LookupChangeActions.Created, model.Id, brandId);
        return Ok(new { model.Id, model.BrandId, model.Name, model.NameAr });
    }

    [HttpPut("models/{id}")]
    public async Task<IActionResult> UpdateModel(Guid id, [FromBody] LookupRequest request)
    {
        var model = await _context.VehicleModels.FindAsync(id)
            ?? throw new KeyNotFoundException("Model not found.");
        var brandId = model.BrandId;
        model.Name = request.Name;
        model.NameAr = request.NameAr;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync(brandId);
        await NotifyLookupChangedAsync(LookupChangeTypes.Models, LookupChangeActions.Updated, model.Id, brandId);
        return NoContent();
    }

    [HttpDelete("models/{id}")]
    public async Task<IActionResult> DeleteModel(Guid id)
    {
        var model = await _context.VehicleModels.FindAsync(id)
            ?? throw new KeyNotFoundException("Model not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.ModelId == id))
            throw new InvalidOperationException("Cannot delete model with existing vehicles.");

        var brandId = model.BrandId;
        _context.VehicleModels.Remove(model);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync(brandId);
        await NotifyLookupChangedAsync(LookupChangeTypes.Models, LookupChangeActions.Deleted, id, brandId);
        return NoContent();
    }

    [HttpPost("models/{id}/photo")]
    [RequestSizeLimit(MaxModelPhotoBytes)]
    [Consumes("multipart/form-data")]
    public async Task<IActionResult> UploadModelPhoto(Guid id, [FromForm] UploadModelPhotoRequest request, CancellationToken cancellationToken)
    {
        var model = await _context.VehicleModels.FindAsync(new object[] { id }, cancellationToken)
            ?? throw new KeyNotFoundException("Model not found.");

        var file = request.File;
        var contentType = ValidateModelPhotoAndGetContentType(file);

        await using var stream = file.OpenReadStream();
        var storageKey = await UploadModelPhotoAsync(model, file, contentType, stream, cancellationToken);

        var mediaAsset = CreateModelPhotoAsset(model, file, contentType, storageKey);
        _context.MediaAssets.Add(mediaAsset);
        model.ImageUrl = BuildMediaUrl(mediaAsset);

        await _context.SaveChangesAsync(cancellationToken);
        await InvalidateLookupCacheAsync(model.BrandId);
        await NotifyLookupChangedAsync(LookupChangeTypes.Models, LookupChangeActions.Updated, model.Id, model.BrandId);
        return Ok(new { model.Id, model.BrandId, model.Name, model.ImageUrl });
    }

    private static string ValidateModelPhotoAndGetContentType(IFormFile file)
    {
        if (file == null || file.Length == 0)
            throw new InvalidOperationException("A photo file is required.");

        if (file.Length > MaxModelPhotoBytes)
            throw new InvalidOperationException("Model photo must be 5 MB or smaller.");

        var extension = Path.GetExtension(file.FileName);
        if (string.IsNullOrWhiteSpace(extension) ||
            !ImageContentTypesByExtension.TryGetValue(extension, out var contentType))
            throw new InvalidOperationException("Model photo extension must be .jpg, .jpeg, .png, or .webp.");

        return contentType;
    }

    private async Task<string> UploadModelPhotoAsync(
        VehicleModel model,
        IFormFile file,
        string contentType,
        Stream stream,
        CancellationToken cancellationToken)
    {
        var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
        var storedFileName = $"{Guid.NewGuid():N}{extension}";
        var uploadRequest = new FileUploadRequest(
            Folder: $"models/{model.BrandId:N}/{model.Id:N}",
            FileName: storedFileName,
            Content: stream,
            ContentType: contentType);

        return await _storage.UploadFileAsync(uploadRequest, cancellationToken);
    }

    private MediaAsset CreateModelPhotoAsset(VehicleModel model, IFormFile file, string contentType, string storageKey) => new()
    {
        Id = Guid.NewGuid(),
        OwnerId = _currentUser.UserId,
        RelatedEntityType = VehicleModelEntityType,
        RelatedEntityId = model.Id,
        Purpose = VehicleModelPhotoPurpose,
        OriginalFileName = Path.GetFileName(file.FileName),
        StorageKey = storageKey,
        ContentType = contentType,
        ByteSize = file.Length,
        AccessToken = CreateAccessToken(),
        IsPrimary = true
    };

    private string BuildMediaUrl(MediaAsset mediaAsset) =>
        Url.Action(
            action: "Download",
            controller: "Media",
            values: new { id = mediaAsset.Id, token = mediaAsset.AccessToken },
            protocol: Request.Scheme,
            host: Request.Host.ToString())!;

    private static string CreateAccessToken() =>
        Convert.ToHexString(RandomNumberGenerator.GetBytes(32)).ToLowerInvariant();

    // Transmission Types

    [HttpPost("transmission-types")]
    public async Task<IActionResult> CreateTransmissionType([FromBody] LookupRequest request)
    {
        if (await _context.TransmissionTypes.AnyAsync(t => t.Name == request.Name))
            throw new InvalidOperationException("Transmission type already exists.");

        var transmissionType = new TransmissionType { Name = request.Name };
        _context.TransmissionTypes.Add(transmissionType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.TransmissionTypes, LookupChangeActions.Created, transmissionType.Id);
        return Ok(new { transmissionType.Id, transmissionType.Name });
    }

    [HttpPut("transmission-types/{id}")]
    public async Task<IActionResult> UpdateTransmissionType(Guid id, [FromBody] LookupRequest request)
    {
        var transmissionType = await _context.TransmissionTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Transmission type not found.");
        transmissionType.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.TransmissionTypes, LookupChangeActions.Updated, transmissionType.Id);
        return NoContent();
    }

    [HttpDelete("transmission-types/{id}")]
    public async Task<IActionResult> DeleteTransmissionType(Guid id)
    {
        var transmissionType = await _context.TransmissionTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Transmission type not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.TransmissionTypeId == id))
            throw new InvalidOperationException("Cannot delete transmission type with existing vehicles.");

        _context.TransmissionTypes.Remove(transmissionType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.TransmissionTypes, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    // Colors

    [HttpPost("colors")]
    public async Task<IActionResult> CreateColor([FromBody] LookupRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.NameAr))
            throw new ArgumentException("Arabic color name is required.");

        if (await _context.VehicleColors.AnyAsync(c => c.Name == request.Name))
            throw new InvalidOperationException("Color already exists.");

        var color = new VehicleColor
        {
            Name = request.Name,
            NameAr = request.NameAr.Trim(),
            HexValue = request.HexValue
        };
        _context.VehicleColors.Add(color);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Colors, LookupChangeActions.Created, color.Id);
        return Ok(new { color.Id, color.Name, color.NameAr, color.HexValue });
    }

    [HttpPut("colors/{id}")]
    public async Task<IActionResult> UpdateColor(Guid id, [FromBody] LookupRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.NameAr))
            throw new ArgumentException("Arabic color name is required.");

        var color = await _context.VehicleColors.FindAsync(id)
            ?? throw new KeyNotFoundException("Color not found.");
        color.Name = request.Name;
        color.NameAr = request.NameAr.Trim();
        color.HexValue = request.HexValue;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Colors, LookupChangeActions.Updated, color.Id);
        return NoContent();
    }

    [HttpDelete("colors/{id}")]
    public async Task<IActionResult> DeleteColor(Guid id)
    {
        var color = await _context.VehicleColors.FindAsync(id)
            ?? throw new KeyNotFoundException("Color not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.ColorId == id))
            throw new InvalidOperationException("Cannot delete color with existing vehicles.");

        _context.VehicleColors.Remove(color);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Colors, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    // Service Categories

    [HttpPost("service-categories")]
    public async Task<IActionResult> CreateServiceCategory([FromBody] LookupRequest request)
    {
        if (await _context.ServiceCategories.AnyAsync(c => c.Name == request.Name))
            throw new InvalidOperationException("Service category already exists.");

        var category = new ServiceCategory { Name = request.Name };
        _context.ServiceCategories.Add(category);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ServiceCategories, LookupChangeActions.Created, category.Id);
        return Ok(new { category.Id, category.Name });
    }

    [HttpPut("service-categories/{id}")]
    public async Task<IActionResult> UpdateServiceCategory(Guid id, [FromBody] LookupRequest request)
    {
        var category = await _context.ServiceCategories.FindAsync(id)
            ?? throw new KeyNotFoundException("Service category not found.");
        category.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ServiceCategories, LookupChangeActions.Updated, category.Id);
        return NoContent();
    }

    [HttpDelete("service-categories/{id}")]
    public async Task<IActionResult> DeleteServiceCategory(Guid id)
    {
        var category = await _context.ServiceCategories.FindAsync(id)
            ?? throw new KeyNotFoundException("Service category not found.");

        if (await _context.Services.AnyAsync(s => s.CategoryId == id))
            throw new InvalidOperationException("Cannot delete category with existing services.");

        _context.ServiceCategories.Remove(category);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ServiceCategories, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    // Services

    [HttpPost("services")]
    public async Task<IActionResult> CreateService([FromBody] ServiceRequest request)
    {
        if (!await _context.ServiceCategories.AnyAsync(c => c.Id == request.CategoryId))
            throw new KeyNotFoundException("Service category not found.");

        if (await _context.Services.AnyAsync(s => s.CategoryId == request.CategoryId && s.Name == request.Name))
            throw new InvalidOperationException("Service already exists in this category.");

        var service = new Service { CategoryId = request.CategoryId, Name = request.Name, Description = request.Description, IsActive = true, RequiresMileage = request.RequiresMileage };
        _context.Services.Add(service);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Services, LookupChangeActions.Created, service.Id, service.CategoryId);
        return Ok(new { service.Id, service.CategoryId, service.Name, service.Description, service.RequiresMileage });
    }

    [HttpPut("services/{id}")]
    public async Task<IActionResult> UpdateService(Guid id, [FromBody] ServiceRequest request)
    {
        var service = await _context.Services.FindAsync(id)
            ?? throw new KeyNotFoundException("Service not found.");
        service.Name = request.Name;
        service.Description = request.Description;
        service.RequiresMileage = request.RequiresMileage;
        if (request.CategoryId != Guid.Empty) service.CategoryId = request.CategoryId;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Services, LookupChangeActions.Updated, service.Id, service.CategoryId);
        return NoContent();
    }

    [HttpDelete("services/{id}")]
    public async Task<IActionResult> DeleteService(Guid id)
    {
        var service = await _context.Services.FindAsync(id)
            ?? throw new KeyNotFoundException("Service not found.");

        if (await _context.WorkshopServices.AnyAsync(ws => ws.ServiceId == id))
            throw new InvalidOperationException("Cannot delete service used by workshops.");

        _context.Services.Remove(service);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Services, LookupChangeActions.Deleted, id, service.CategoryId);
        return NoContent();
    }

    // Reminder Types

    [HttpPost("reminder-types")]
    public async Task<IActionResult> CreateReminderType([FromBody] LookupRequest request)
    {
        if (await _context.ReminderTypes.AnyAsync(r => r.Name == request.Name))
            throw new InvalidOperationException("Reminder type already exists.");

        var reminderType = new ReminderType { Name = request.Name };
        _context.ReminderTypes.Add(reminderType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ReminderTypes, LookupChangeActions.Created, reminderType.Id);
        return Ok(new { reminderType.Id, reminderType.Name });
    }

    [HttpPut("reminder-types/{id}")]
    public async Task<IActionResult> UpdateReminderType(Guid id, [FromBody] LookupRequest request)
    {
        var reminderType = await _context.ReminderTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Reminder type not found.");
        reminderType.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ReminderTypes, LookupChangeActions.Updated, reminderType.Id);
        return NoContent();
    }

    [HttpDelete("reminder-types/{id}")]
    public async Task<IActionResult> DeleteReminderType(Guid id)
    {
        var reminderType = await _context.ReminderTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Reminder type not found.");
        _context.ReminderTypes.Remove(reminderType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ReminderTypes, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    private Task NotifyLookupChangedAsync(
        string type,
        string action,
        Guid entityId,
        Guid? parentId = null)
    {
        return _lookupChangeNotifier.NotifyLookupChangedAsync(
            new LookupChangedEvent
            {
                Type = type,
                Action = action,
                EntityId = entityId,
                ParentId = parentId
            },
            HttpContext.RequestAborted);
    }
}
