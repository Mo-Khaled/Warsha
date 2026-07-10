using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using System.Security.Cryptography;
using Warsha.API.Application.DTOs.Vehicle;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

public class UploadVehiclePhotoRequest
{
    public IFormFile File { get; set; } = null!;
}

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "CUSTOMER")]
public class VehicleController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IFeatureGateService _featureGate;
    private readonly IStorageService _storage;

    private static readonly HashSet<string> AllowedImageContentTypes = new(StringComparer.OrdinalIgnoreCase)
    {
        "image/jpeg",
        "image/png",
        "image/webp"
    };

    private static readonly HashSet<string> AllowedImageExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".jpg",
        ".jpeg",
        ".png",
        ".webp"
    };

    private const long MaxVehiclePhotoBytes = 5 * 1024 * 1024;
    private const string VehicleEntityType = "Vehicle";
    private const string VehiclePhotoPurpose = "VehiclePhoto";

    public VehicleController(
        WarshaDbContext context,
        ICurrentUserService currentUser,
        IFeatureGateService featureGate,
        IStorageService storage)
    {
        _context = context;
        _currentUser = currentUser;
        _featureGate = featureGate;
        _storage = storage;
    }

    [HttpPost]
    public async Task<ActionResult<VehicleDto>> Create([FromBody] CreateVehicleRequest request)
    {
        if (!await _featureGate.CanAddVehicleAsync(_currentUser.UserId))
            throw new InvalidOperationException("Vehicle limit reached. Upgrade to Premium for unlimited vehicles.");

        var model = await _context.VehicleModels.FindAsync(request.ModelId)
            ?? throw new InvalidOperationException("Invalid model.");

        if (model.BrandId != request.BrandId)
            throw new InvalidOperationException("Model does not belong to the selected brand.");

        var transmissionTypeExists = await _context.TransmissionTypes
            .AnyAsync(t => t.Id == request.TransmissionTypeId);
        if (!transmissionTypeExists)
            throw new InvalidOperationException("Invalid transmission type.");

        if (request.Year < 1900 || request.Year > DateTime.UtcNow.Year + 1)
            throw new InvalidOperationException("Invalid vehicle year.");

        if (request.Mileage < 0)
            throw new InvalidOperationException("Mileage must be >= 0.");

        var duplicate = await _context.Vehicles.IgnoreQueryFilters()
            .AnyAsync(v => v.PlateNumber == request.PlateNumber);
        if (duplicate)
            throw new InvalidOperationException("This plate number is already registered.");

        var vehicle = new Vehicle
        {
            OwnerId = _currentUser.UserId,
            BrandId = request.BrandId,
            ModelId = request.ModelId,
            Year = request.Year,
            PlateNumber = request.PlateNumber,
            ColorId = request.ColorId,
            TransmissionTypeId = request.TransmissionTypeId,
            Mileage = request.Mileage
        };

        _context.Vehicles.Add(vehicle);
        await SaveChangesHandlingPlateConflictAsync();

        return Ok(await GetVehicleDto(vehicle.Id));
    }

    private async Task SaveChangesHandlingPlateConflictAsync()
    {
        try
        {
            await _context.SaveChangesAsync();
        }
        catch (DbUpdateException exception) when (IsPlateNumberUniqueViolation(exception))
        {
            throw new InvalidOperationException("This plate number is already registered.");
        }
    }

    private static bool IsPlateNumberUniqueViolation(DbUpdateException exception)
    {
        return exception.InnerException is PostgresException postgresException
            && postgresException.SqlState == PostgresErrorCodes.UniqueViolation
            && postgresException.ConstraintName?.Contains("PlateNumber", StringComparison.OrdinalIgnoreCase) == true;
    }

    [HttpGet]
    public async Task<ActionResult<List<VehicleDto>>> ListMyVehicles()
    {
        var vehicles = await VehicleQuery()
            .Where(v => v.OwnerId == _currentUser.UserId)
            .ToListAsync();
        return Ok(vehicles);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<VehicleDto>> GetVehicle(Guid id)
    {
        var vehicle = await GetVehicleDto(id);
        if (vehicle.OwnerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("Access denied.");
        return Ok(vehicle);
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<VehicleDto>> Update(Guid id, [FromBody] UpdateVehicleRequest request)
    {
        var vehicle = await _context.Vehicles.FirstOrDefaultAsync(v => v.Id == id)
            ?? throw new KeyNotFoundException("Vehicle not found.");

        if (request.ColorId.HasValue) vehicle.ColorId = request.ColorId;
        if (request.TransmissionTypeId.HasValue)
        {
            var transmissionTypeExists = await _context.TransmissionTypes
                .AnyAsync(t => t.Id == request.TransmissionTypeId.Value);
            if (!transmissionTypeExists)
                throw new InvalidOperationException("Invalid transmission type.");

            vehicle.TransmissionTypeId = request.TransmissionTypeId.Value;
        }
        if (request.Mileage.HasValue)
        {
            if (request.Mileage.Value < 0)
                throw new InvalidOperationException("Mileage must be >= 0.");
            vehicle.Mileage = request.Mileage.Value;
        }

        await _context.SaveChangesAsync();
        return Ok(await GetVehicleDto(id));
    }

    [HttpPost("{id}/photo")]
    [RequestSizeLimit(MaxVehiclePhotoBytes)]
    [Consumes("multipart/form-data")]
    public async Task<ActionResult<VehicleDto>> UploadPhoto(Guid id, [FromForm] UploadVehiclePhotoRequest request, CancellationToken cancellationToken)
    {
        var file = request.File;
        var vehicle = await GetOwnedVehicleAsync(id, cancellationToken);
        ValidateVehiclePhoto(file);

        await using var stream = file.OpenReadStream();
        var storageKey = await UploadVehiclePhotoAsync(
            vehicle,
            file,
            stream,
            cancellationToken);

        var mediaAsset = CreateVehiclePhotoAsset(vehicle, file, storageKey);
        await MarkExistingVehiclePhotosNonPrimaryAsync(vehicle.Id, cancellationToken);
        vehicle.ImageUrl = BuildMediaUrl(mediaAsset);
        _context.MediaAssets.Add(mediaAsset);

        await _context.SaveChangesAsync(cancellationToken);
        return Ok(await GetVehicleDto(id));
    }

    [HttpPatch("{id}/mileage")]
    public async Task<IActionResult> UpdateMileage(Guid id, [FromBody] int mileage)
    {
        var vehicle = await _context.Vehicles.FirstOrDefaultAsync(v => v.Id == id)
            ?? throw new KeyNotFoundException("Vehicle not found.");

        if (mileage < 0)
            throw new InvalidOperationException("Mileage must be >= 0.");

        vehicle.Mileage = mileage;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var vehicle = await _context.Vehicles.FirstOrDefaultAsync(v => v.Id == id)
            ?? throw new KeyNotFoundException("Vehicle not found.");

        var hasActiveBookings = await _context.Bookings.AnyAsync(b =>
            b.VehicleId == id &&
            b.Status != BookingStatus.CANCELLED &&
            b.Status != BookingStatus.COMPLETED &&
            b.Status != BookingStatus.REJECTED);

        if (hasActiveBookings)
            throw new InvalidOperationException("Cannot delete a vehicle with active bookings. Cancel or complete them first.");

        _context.Vehicles.Remove(vehicle);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    private IQueryable<VehicleDto> VehicleQuery() => _context.Vehicles
        .Include(v => v.Brand).Include(v => v.Model)
        .Include(v => v.Color).Include(v => v.TransmissionType)
        .Select(v => new VehicleDto
        {
            Id = v.Id, OwnerId = v.OwnerId,
            BrandId = v.BrandId, BrandName = v.Brand.Name,
            ModelId = v.ModelId, ModelName = v.Model.Name,
            Year = v.Year, PlateNumber = v.PlateNumber,
            ColorId = v.ColorId, ColorName = v.Color != null ? v.Color.Name : null,
            TransmissionTypeId = v.TransmissionTypeId, TransmissionTypeName = v.TransmissionType.Name,
            Mileage = v.Mileage, ImageUrl = v.ImageUrl, CreatedAt = v.CreatedAt
        });

    private async Task<VehicleDto> GetVehicleDto(Guid id) =>
        await VehicleQuery().FirstOrDefaultAsync(v => v.Id == id)
        ?? throw new KeyNotFoundException("Vehicle not found.");

    private void ValidateVehiclePhoto(IFormFile file)
    {
        if (file == null || file.Length == 0)
            throw new InvalidOperationException("A photo file is required.");

        if (file.Length > MaxVehiclePhotoBytes)
            throw new InvalidOperationException("Vehicle photo must be 5 MB or smaller.");

        if (!AllowedImageContentTypes.Contains(file.ContentType))
            throw new InvalidOperationException("Vehicle photo must be a JPEG, PNG, or WebP image.");

        var extension = Path.GetExtension(file.FileName);
        if (string.IsNullOrWhiteSpace(extension) || !AllowedImageExtensions.Contains(extension))
            throw new InvalidOperationException("Vehicle photo extension must be .jpg, .jpeg, .png, or .webp.");
    }

    private async Task<Vehicle> GetOwnedVehicleAsync(Guid id, CancellationToken cancellationToken)
    {
        var vehicle = await _context.Vehicles.FirstOrDefaultAsync(v => v.Id == id, cancellationToken)
            ?? throw new KeyNotFoundException("Vehicle not found.");

        if (vehicle.OwnerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("Access denied.");

        return vehicle;
    }

    private async Task<string> UploadVehiclePhotoAsync(
        Vehicle vehicle,
        IFormFile file,
        Stream stream,
        CancellationToken cancellationToken)
    {
        var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
        var storedFileName = $"{Guid.NewGuid():N}{extension}";
        var uploadRequest = new FileUploadRequest(
            Folder: $"vehicles/{vehicle.OwnerId:N}/{vehicle.Id:N}",
            FileName: storedFileName,
            Content: stream,
            ContentType: file.ContentType);

        return await _storage.UploadFileAsync(uploadRequest, cancellationToken);
    }

    private static MediaAsset CreateVehiclePhotoAsset(Vehicle vehicle, IFormFile file, string storageKey) => new()
    {
        Id = Guid.NewGuid(),
        OwnerId = vehicle.OwnerId,
        VehicleId = vehicle.Id,
        RelatedEntityType = VehicleEntityType,
        RelatedEntityId = vehicle.Id,
        Purpose = VehiclePhotoPurpose,
        OriginalFileName = Path.GetFileName(file.FileName),
        StorageKey = storageKey,
        ContentType = file.ContentType,
        ByteSize = file.Length,
        AccessToken = CreateAccessToken(),
        IsPrimary = true
    };

    private async Task MarkExistingVehiclePhotosNonPrimaryAsync(Guid vehicleId, CancellationToken cancellationToken)
    {
        var primaryAssets = await _context.MediaAssets
            .Where(a => a.VehicleId == vehicleId && a.Purpose == VehiclePhotoPurpose && a.IsPrimary)
            .ToListAsync(cancellationToken);

        foreach (var asset in primaryAssets)
        {
            asset.IsPrimary = false;
        }
    }

    private string BuildMediaUrl(MediaAsset mediaAsset) =>
        Url.Action(
            action: "Download",
            controller: "Media",
            values: new { id = mediaAsset.Id, token = mediaAsset.AccessToken },
            protocol: Request.Scheme,
            host: Request.Host.ToString())!;

    private static string CreateAccessToken() =>
        Convert.ToHexString(RandomNumberGenerator.GetBytes(32)).ToLowerInvariant();
}
