using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Common;
using Warsha.API.Application.DTOs.Workshop;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

public class UploadWorkshopPhotoRequest
{
    public IFormFile File { get; set; } = null!;
}

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class WorkshopController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly ICacheService _cache;
    private readonly IStorageService _storage;
    private readonly ICustomerVehicleBrandService _brandVisibility;
    private static readonly TimeSpan WorkshopCacheDuration = TimeSpan.FromMinutes(10);
    private static readonly TimeSpan WorkshopListCacheDuration = TimeSpan.FromMinutes(3);
    internal const string SearchKeySet = "workshop:search:keys";
    internal const string NearbyKeySet = "workshop:nearby:keys";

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

    private const long MaxWorkshopPhotoBytes = 5 * 1024 * 1024;
    private const string WorkshopEntityType = "Workshop";
    private const string WorkshopPhotoPurpose = "WorkshopPhoto";

    // The client's day-of-week index is Monday-first (0=Monday..6=Sunday) while
    // the stored WorkshopWorkingHours.DayOfWeek is a raw cast of that same index
    // into System.DayOfWeek (which is Sunday-first) — the two conventions cancel
    // out for round-tripping the index itself, so this name list (not
    // DayOfWeek.ToString()) is the source of truth for a human-readable label.
    private static readonly string[] ClientDayNames =
        { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" };

    public WorkshopController(
        WarshaDbContext context,
        ICurrentUserService currentUser,
        ICacheService cache,
        IStorageService storage,
        ICustomerVehicleBrandService brandVisibility)
    {
        _context = context;
        _currentUser = currentUser;
        _cache = cache;
        _storage = storage;
        _brandVisibility = brandVisibility;
    }

    [HttpPost]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<WorkshopDto>> Create([FromBody] CreateWorkshopRequest request)
    {

        if (await _context.Workshops.AnyAsync(w => w.OwnerId == _currentUser.UserId))
            throw new InvalidOperationException("You already have a workshop.");

        await ValidatePhoneNumbersAsync(request.PhoneNumbers, currentWorkshopId: null);
        await ValidateBrandsAsync(request.ServesAllBrands, request.BrandIds);

        var workshop = new Workshop
        {
            OwnerId = _currentUser.UserId,
            Name = request.Name,
            Description = request.Description,
            City = request.City,
            Street = request.Street,
            PostalCode = request.PostalCode,
            Landmark = request.Landmark,
            MapsUrl = request.MapsUrl,
            Latitude = request.Latitude,
            Longitude = request.Longitude,
            ApprovalStatus = ApprovalStatus.PENDING,
            IsActive = true,
            ServesAllBrands = request.ServesAllBrands
        };

        _context.Workshops.Add(workshop);
        await _context.SaveChangesAsync();

        foreach (var serviceId in request.ServiceIds)
        {
            _context.WorkshopServices.Add(new WorkshopService
            {
                WorkshopId = workshop.Id,
                ServiceId = serviceId
            });
        }

        if (!request.ServesAllBrands)
        {
            foreach (var brandId in request.BrandIds)
            {
                _context.WorkshopBrands.Add(new WorkshopBrand
                {
                    WorkshopId = workshop.Id,
                    BrandId = brandId
                });
            }
        }

        foreach (var phone in request.PhoneNumbers)
        {
            _context.WorkshopPhoneNumbers.Add(new WorkshopPhoneNumber
            {
                WorkshopId = workshop.Id,
                Number = phone.Number,
                Type = Enum.Parse<PhoneNumberType>(phone.Type)
            });
        }

        await NotifyAdminsAsync(
            "New Workshop Submitted",
            $"{workshop.Name} was submitted for approval by {_currentUser.Email}.");

        await _context.SaveChangesAsync();

        await _cache.RemoveTrackedAsync(SearchKeySet);
        await _cache.RemoveTrackedAsync(NearbyKeySet);
        return Ok(await GetWorkshopDto(workshop.Id));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<WorkshopDto>> GetWorkshop(Guid id)
    {
        var result = await _cache.GetOrSetAsync($"workshop:detail:{id}",
            () => GetWorkshopDto(id), WorkshopCacheDuration);
        return Ok(result);
    }

    [HttpGet("my")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<WorkshopDto>> GetMyWorkshop()
    {
        var workshop = await _context.Workshops
            .FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("You don't have a workshop.");

        return Ok(await GetWorkshopDto(workshop.Id));
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateWorkshop(Guid id, [FromBody] UpdateWorkshopRequest request)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        if (workshop.OwnerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("Access denied.");

        if (request.Name != null)
            AddPendingUpdate(workshop.Id, "Name", workshop.Name, request.Name);
        if (request.Description != null)
            AddPendingUpdate(workshop.Id, "Description", workshop.Description, request.Description);
        if (request.City != null)
            AddPendingUpdate(workshop.Id, "City", workshop.City, request.City);
        if (request.Street != null)
            AddPendingUpdate(workshop.Id, "Street", workshop.Street, request.Street);
        if (request.PostalCode != null)
            AddPendingUpdate(workshop.Id, "PostalCode", workshop.PostalCode, request.PostalCode);
        if (request.Landmark != null)
            AddPendingUpdate(workshop.Id, "Landmark", workshop.Landmark, request.Landmark);
        if (request.MapsUrl != null)
            AddPendingUpdate(workshop.Id, "MapsUrl", workshop.MapsUrl, request.MapsUrl);

        if (request.Latitude.HasValue && request.Longitude.HasValue)
        {
            var currentLocation = new WorkshopLocationUpdateDto
            {
                Latitude = workshop.Latitude,
                Longitude = workshop.Longitude
            };
            var newLocation = new WorkshopLocationUpdateDto
            {
                Latitude = request.Latitude,
                Longitude = request.Longitude
            };

            AddPendingUpdate(
                workshop.Id, "Location",
                JsonSerializer.Serialize(currentLocation),
                JsonSerializer.Serialize(newLocation));
        }

        if (request.PhoneNumbers != null)
        {
            await ValidatePhoneNumbersAsync(request.PhoneNumbers, currentWorkshopId: workshop.Id);

            var currentPhones = await _context.WorkshopPhoneNumbers
                .Where(p => p.WorkshopId == workshop.Id)
                .Select(p => new WorkshopPhoneNumberDto { Number = p.Number, Type = p.Type.ToString() })
                .ToListAsync();

            AddPendingUpdate(
                workshop.Id, "PhoneNumbers",
                JsonSerializer.Serialize(currentPhones),
                JsonSerializer.Serialize(request.PhoneNumbers));
        }

        if (request.BrandIds != null || request.ServesAllBrands.HasValue)
        {
            var newServesAllBrands = request.ServesAllBrands ?? workshop.ServesAllBrands;
            var newBrandIds = request.BrandIds ?? await _context.WorkshopBrands
                .Where(wb => wb.WorkshopId == workshop.Id)
                .Select(wb => wb.BrandId)
                .ToListAsync();

            await ValidateBrandsAsync(newServesAllBrands, newBrandIds);

            var currentBrands = new WorkshopBrandsUpdateDto
            {
                ServesAllBrands = workshop.ServesAllBrands,
                BrandIds = await _context.WorkshopBrands
                    .Where(wb => wb.WorkshopId == workshop.Id)
                    .Select(wb => wb.BrandId)
                    .ToListAsync()
            };
            var newBrands = new WorkshopBrandsUpdateDto
            {
                ServesAllBrands = newServesAllBrands,
                BrandIds = newBrandIds
            };

            AddPendingUpdate(
                workshop.Id, "Brands",
                JsonSerializer.Serialize(currentBrands),
                JsonSerializer.Serialize(newBrands));
        }

        await _context.SaveChangesAsync();

        await _cache.RemoveAsync($"workshop:detail:{id}");
        return Ok(new { message = "Update submitted for admin approval." });
    }

    [HttpPost("{id}/photos")]
    [RequestSizeLimit(MaxWorkshopPhotoBytes)]
    [Consumes("multipart/form-data")]
    public async Task<ActionResult<WorkshopDto>> UploadPhoto(Guid id, [FromForm] UploadWorkshopPhotoRequest request, CancellationToken cancellationToken)
    {
        var file = request.File;
        var workshop = await GetOwnedWorkshopAsync(id, cancellationToken);
        ValidateWorkshopPhoto(file);

        await using var stream = file.OpenReadStream();
        var storageKey = await UploadWorkshopPhotoAsync(workshop, file, stream, cancellationToken);

        var mediaAsset = CreateWorkshopPhotoAsset(workshop, file, storageKey);
        _context.MediaAssets.Add(mediaAsset);
        _context.WorkshopPhotos.Add(new WorkshopPhoto
        {
            WorkshopId = workshop.Id,
            Url = BuildMediaUrl(mediaAsset)
        });

        await _context.SaveChangesAsync(cancellationToken);
        await _cache.RemoveAsync($"workshop:detail:{id}");
        return Ok(await GetWorkshopDto(id));
    }

    [HttpDelete("{id}/photos/{photoId}")]
    public async Task<ActionResult<WorkshopDto>> DeletePhoto(Guid id, Guid photoId, CancellationToken cancellationToken)
    {
        await GetOwnedWorkshopAsync(id, cancellationToken);

        var photo = await _context.WorkshopPhotos
            .FirstOrDefaultAsync(p => p.Id == photoId && p.WorkshopId == id, cancellationToken)
            ?? throw new KeyNotFoundException("Photo not found.");

        _context.WorkshopPhotos.Remove(photo);
        await _context.SaveChangesAsync(cancellationToken);
        await _cache.RemoveAsync($"workshop:detail:{id}");
        return Ok(await GetWorkshopDto(id));
    }

    [HttpGet("search")]
    public async Task<ActionResult<List<WorkshopDto>>> SearchWorkshops(
        [FromQuery] string? query, [FromQuery] string? category)
    {
        var brandIds = await _brandVisibility.GetVisibleBrandIdsAsync();
        var cacheKey = $"workshop:search:{query ?? "all"}:{category ?? "all"}:{BrandCacheSuffix(brandIds)}";
        var cached = await _cache.GetAsync<List<WorkshopDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var workshops = _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.WorkshopBrands).ThenInclude(wb => wb.Brand)
            .Include(w => w.Photos)
            .Include(w => w.PhoneNumbers)
            .Include(w => w.Branches)
            .Where(w => w.ApprovalStatus == ApprovalStatus.APPROVED && w.IsActive);

        if (!string.IsNullOrWhiteSpace(query))
            workshops = workshops.Where(w => EF.Functions.ILike(w.Name, $"%{query}%"));

        if (!string.IsNullOrWhiteSpace(category))
            workshops = workshops.Where(w => w.WorkshopServices.Any(ws => ws.Service.Name == category));

        if (brandIds != null)
            workshops = workshops.Where(w => w.ServesAllBrands || w.WorkshopBrands.Any(wb => brandIds.Contains(wb.BrandId)));

        var result = await workshops
            .OrderByDescending(w => w.Owner.Subscriptions
                .Any(s => s.Status == SubscriptionStatus.ACTIVE && s.Plan.AllowPriorityListing && s.EndDate > DateTime.UtcNow))
            .ThenByDescending(w => w.RatingAverage)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description,
                City = w.City, Street = w.Street, PostalCode = w.PostalCode, Landmark = w.Landmark, MapsUrl = w.MapsUrl,
                PhoneNumbers = w.PhoneNumbers.Select(p => new WorkshopPhoneNumberDto
                {
                    Number = p.Number, Type = p.Type.ToString()
                }).ToList(),
                Latitude = w.Latitude, Longitude = w.Longitude,
                RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
                ApprovalStatus = w.ApprovalStatus.ToString(), IsActive = w.IsActive, IsOpen = w.IsOpen,
                Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
                ServiceIds = w.WorkshopServices.Select(ws => ws.ServiceId).ToList(),
                Brands = w.WorkshopBrands.Select(wb => wb.Brand.Name).ToList(),
                BrandIds = w.WorkshopBrands.Select(wb => wb.BrandId).ToList(),
                ServesAllBrands = w.ServesAllBrands,
                Photos = w.Photos.Select(p => p.Url).ToList(),
                Branches = w.Branches.Select(b => new WorkshopBranchDto
                {
                    Id = b.Id, Name = b.Name,
                    City = b.City, Street = b.Street, PostalCode = b.PostalCode, Landmark = b.Landmark, MapsUrl = b.MapsUrl,
                    Latitude = b.Latitude, Longitude = b.Longitude,
                    PhoneNumber = b.PhoneNumber, IsActive = b.IsActive
                }).ToList(),
                CreatedAt = w.CreatedAt,
                IsPremium = w.Owner.Subscriptions.Any(s => s.Status == SubscriptionStatus.ACTIVE && s.EndDate > DateTime.UtcNow && s.Plan.Tier == SubscriptionTier.PREMIUM),
                IsFeatured = w.IsAdminFeatured || w.Owner.Subscriptions.Any(s => s.Status == SubscriptionStatus.ACTIVE && s.EndDate > DateTime.UtcNow && s.Plan.AllowFeaturedBadge)
            }).ToListAsync();

        await _cache.SetAsync(cacheKey, result, WorkshopListCacheDuration);
        await _cache.TrackKeyAsync(SearchKeySet, cacheKey, WorkshopListCacheDuration);
        return Ok(result);
    }

    [HttpGet("nearby")]
    public async Task<ActionResult<List<WorkshopDto>>> NearbyWorkshops(
        [FromQuery] double latitude, [FromQuery] double longitude, [FromQuery] double radiusKm = 10)
    {
        var brandIds = await _brandVisibility.GetVisibleBrandIdsAsync();
        var cacheKey = $"workshop:nearby:{latitude:F4}:{longitude:F4}:{radiusKm}:{BrandCacheSuffix(brandIds)}";
        var cached = await _cache.GetAsync<List<WorkshopDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        // A workshop is a nearby candidate if either its main location or at
        // least one active branch has coordinates — the in-memory Haversine
        // scan below then finds the closest of all those locations.
        var workshops = await _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.WorkshopBrands).ThenInclude(wb => wb.Brand)
            .Include(w => w.Photos)
            .Include(w => w.WorkingHours)
            .Include(w => w.PhoneNumbers)
            .Include(w => w.Branches)
            .Where(w => w.ApprovalStatus == ApprovalStatus.APPROVED && w.IsActive
                && (w.Latitude.HasValue && w.Longitude.HasValue
                    || w.Branches.Any(b => b.IsActive && b.Latitude.HasValue && b.Longitude.HasValue)))
            .ToListAsync();

        var nearby = workshops
            .Select(w => (Workshop: w, Match: GetClosestLocation(w, latitude, longitude)))
            .Where(x => x.Match != null && x.Match.Value.DistanceKm <= radiusKm)
            .Where(x => brandIds == null || x.Workshop.ServesAllBrands || x.Workshop.WorkshopBrands.Any(wb => brandIds.Contains(wb.BrandId)))
            .Select(x => new WorkshopDto
            {
                Id = x.Workshop.Id, OwnerId = x.Workshop.OwnerId, OwnerName = x.Workshop.Owner.FullName,
                Name = x.Workshop.Name, Description = x.Workshop.Description,
                City = x.Workshop.City, Street = x.Workshop.Street, PostalCode = x.Workshop.PostalCode,
                Landmark = x.Workshop.Landmark, MapsUrl = x.Workshop.MapsUrl,
                PhoneNumbers = x.Workshop.PhoneNumbers.Select(p => new WorkshopPhoneNumberDto
                {
                    Number = p.Number, Type = p.Type.ToString()
                }).ToList(),
                Latitude = x.Workshop.Latitude, Longitude = x.Workshop.Longitude,
                RatingAverage = x.Workshop.RatingAverage, ReviewCount = x.Workshop.ReviewCount,
                ApprovalStatus = x.Workshop.ApprovalStatus.ToString(), IsActive = x.Workshop.IsActive, IsOpen = x.Workshop.IsOpen,
                Services = x.Workshop.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
                ServiceIds = x.Workshop.WorkshopServices.Select(ws => ws.ServiceId).ToList(),
                Brands = x.Workshop.WorkshopBrands.Select(wb => wb.Brand.Name).ToList(),
                BrandIds = x.Workshop.WorkshopBrands.Select(wb => wb.BrandId).ToList(),
                ServesAllBrands = x.Workshop.ServesAllBrands,
                Photos = x.Workshop.Photos.Select(p => p.Url).ToList(),
                WorkingHours = x.Workshop.WorkingHours.OrderBy(wh => wh.DayOfWeek).Select(wh => new WorkingHoursDto
                {
                    DayOfWeek = (int)wh.DayOfWeek,
                    DayName = ClientDayNames[(int)wh.DayOfWeek],
                    IsClosed = wh.IsClosed,
                    OpenTime = wh.OpenTime.HasValue ? wh.OpenTime.Value.ToString("HH:mm") : null,
                    CloseTime = wh.CloseTime.HasValue ? wh.CloseTime.Value.ToString("HH:mm") : null
                }).ToList(),
                Branches = x.Workshop.Branches.Select(b => new WorkshopBranchDto
                {
                    Id = b.Id, Name = b.Name,
                    City = b.City, Street = b.Street, PostalCode = b.PostalCode, Landmark = b.Landmark, MapsUrl = b.MapsUrl,
                    Latitude = b.Latitude, Longitude = b.Longitude,
                    PhoneNumber = b.PhoneNumber, IsActive = b.IsActive
                }).ToList(),
                CreatedAt = x.Workshop.CreatedAt,
                IsPremium = x.Workshop.Owner.Subscriptions.Any(s => s.Status == SubscriptionStatus.ACTIVE && s.EndDate > DateTime.UtcNow && s.Plan.Tier == SubscriptionTier.PREMIUM),
                IsFeatured = x.Workshop.IsAdminFeatured || x.Workshop.Owner.Subscriptions.Any(s => s.Status == SubscriptionStatus.ACTIVE && s.EndDate > DateTime.UtcNow && s.Plan.AllowFeaturedBadge),
                DistanceKm = Math.Round(x.Match!.Value.DistanceKm, 2),
                MatchedBranchId = x.Match.Value.BranchId,
                MatchedBranchName = x.Match.Value.BranchName
            })
            .OrderBy(dto => dto.DistanceKm)
            .ToList();

        await _cache.SetAsync(cacheKey, nearby, WorkshopListCacheDuration);
        await _cache.TrackKeyAsync(NearbyKeySet, cacheKey, WorkshopListCacheDuration);
        return Ok(nearby);
    }

    // Finds the closest of a workshop's main location and its active branches
    // to the given point. Returns null only if none of them have coordinates
    // (shouldn't happen given NearbyWorkshops' DB filter, but kept defensive).
    private static (double DistanceKm, Guid? BranchId, string? BranchName)? GetClosestLocation(
        Workshop workshop, double latitude, double longitude)
    {
        (double DistanceKm, Guid? BranchId, string? BranchName)? closest = null;

        if (workshop.Latitude.HasValue && workshop.Longitude.HasValue)
        {
            var distance = GetDistanceKm(latitude, longitude, workshop.Latitude.Value, workshop.Longitude.Value);
            closest = (distance, null, null);
        }

        foreach (var branch in workshop.Branches.Where(b => b.IsActive && b.Latitude.HasValue && b.Longitude.HasValue))
        {
            var distance = GetDistanceKm(latitude, longitude, branch.Latitude!.Value, branch.Longitude!.Value);
            if (closest == null || distance < closest.Value.DistanceKm)
                closest = (distance, branch.Id, branch.Name);
        }

        return closest;
    }

    private static string BrandCacheSuffix(List<Guid>? brandIds) =>
        brandIds == null ? "all" : string.Join(",", brandIds.OrderBy(id => id));

    private async Task NotifyAdminsAsync(string title, string message)
    {
        var adminIds = await _context.Users
            .Where(u => u.Role.Name == "ADMIN")
            .Select(u => u.Id)
            .ToListAsync();

        foreach (var adminId in adminIds)
        {
            _context.Notifications.Add(new Notification
            {
                UserId = adminId,
                Type = NotificationType.ADMIN_ALERT,
                Title = title,
                Message = message
            });
        }
    }

    private async Task ValidatePhoneNumbersAsync(List<WorkshopPhoneNumberRequest> phoneNumbers, Guid? currentWorkshopId)
    {
        foreach (var phone in phoneNumbers)
        {
            if (!Enum.TryParse<PhoneNumberType>(phone.Type, out var type))
                throw new InvalidOperationException($"Invalid phone number type: {phone.Type}");

            if (!EgyptPhoneValidator.IsValid(phone.Number, type))
                throw new InvalidOperationException($"'{phone.Number}' is not a valid {phone.Type} number for Egypt.");
        }

        await EnsurePhoneNumbersAreUniqueAsync(phoneNumbers.Select(p => p.Number), currentWorkshopId);
    }

    // A phone number must be unique across every workshop's contact numbers
    // and every verified account's phone, except a workshop owner may reuse
    // their own account's number on their own workshop.
    private async Task EnsurePhoneNumbersAreUniqueAsync(IEnumerable<string> numbers, Guid? currentWorkshopId)
    {
        var normalizedSubmitted = numbers.Select(NormalizePhoneForComparison).ToList();

        var otherWorkshopNumbers = await _context.WorkshopPhoneNumbers
            .Where(p => currentWorkshopId == null || p.WorkshopId != currentWorkshopId)
            .Select(p => p.Number)
            .ToListAsync();

        if (otherWorkshopNumbers.Any(existing => normalizedSubmitted.Contains(NormalizePhoneForComparison(existing))))
            throw new InvalidOperationException("One of these phone numbers is already registered to another workshop.");

        // Excludes the current owner's own account so they may reuse their
        // own number on their own workshop — that's the only permitted case.
        var otherUserPhones = await _context.Users
            .Where(u => u.Id != _currentUser.UserId && u.EmailVerified && u.Phone != null)
            .Select(u => u.Phone!)
            .ToListAsync();

        if (otherUserPhones.Any(existing => normalizedSubmitted.Contains(NormalizePhoneForComparison(existing))))
            throw new InvalidOperationException("One of these phone numbers is already associated with another account.");
    }

    private static string NormalizePhoneForComparison(string phone)
    {
        var digitsOnly = new string(phone.Where(char.IsDigit).ToArray());
        return digitsOnly.Length > 11 && digitsOnly.StartsWith("20")
            ? digitsOnly[2..]
            : digitsOnly;
    }

    private async Task ValidateBrandsAsync(bool servesAllBrands, List<Guid> brandIds)
    {
        if (servesAllBrands) return;

        if (brandIds.Count == 0)
            throw new InvalidOperationException("Select at least one brand or mark this workshop as serving all brands.");

        var distinctIds = brandIds.Distinct().ToList();
        var validCount = await _context.VehicleBrands.CountAsync(b => distinctIds.Contains(b.Id));
        if (validCount != distinctIds.Count)
            throw new InvalidOperationException("One or more selected brands do not exist.");
    }

    private void AddPendingUpdate(Guid workshopId, string field, string? oldValue, string? newValue)
    {
        _context.WorkshopPendingUpdates.Add(new WorkshopPendingUpdate
        {
            WorkshopId = workshopId,
            FieldName = field,
            OldValue = oldValue,
            NewValue = newValue,
            Status = ApprovalStatus.PENDING
        });
    }

    [HttpPost("{id}/resubmit")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> Resubmit(Guid id, CancellationToken cancellationToken)
    {
        var workshop = await GetOwnedWorkshopAsync(id, cancellationToken);

        if (workshop.ApprovalStatus != ApprovalStatus.NEEDS_CHANGES)
            throw new InvalidOperationException("Only a workshop marked as needing changes can be resubmitted.");

        workshop.ApprovalStatus = ApprovalStatus.PENDING;
        await _context.SaveChangesAsync(cancellationToken);

        await _cache.RemoveAsync($"workshop:detail:{id}");
        return Ok(await GetWorkshopDto(id));
    }

    [HttpPost("{id}/toggle-open")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> ToggleOpen(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        if (workshop.OwnerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("Access denied.");

        workshop.IsOpen = !workshop.IsOpen;
        await _context.SaveChangesAsync();

        await _cache.RemoveAsync($"workshop:detail:{id}");
        await _cache.RemoveTrackedAsync(SearchKeySet);
        await _cache.RemoveTrackedAsync(NearbyKeySet);
        return Ok(new { workshop.IsOpen });
    }

    [HttpPut("{id}/working-hours")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> SetWorkingHours(Guid id, [FromBody] List<SetWorkingHoursRequest> request)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        if (workshop.OwnerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("Access denied.");

        var existing = await _context.WorkshopWorkingHours
            .Where(wh => wh.WorkshopId == id).ToListAsync();
        _context.WorkshopWorkingHours.RemoveRange(existing);

        foreach (var day in request)
        {
            _context.WorkshopWorkingHours.Add(new WorkshopWorkingHours
            {
                WorkshopId = id,
                DayOfWeek = (DayOfWeek)day.DayOfWeek,
                IsClosed = day.IsClosed,
                OpenTime = day.IsClosed ? null : TimeOnly.Parse(day.OpenTime!),
                CloseTime = day.IsClosed ? null : TimeOnly.Parse(day.CloseTime!)
            });
        }

        await _context.SaveChangesAsync();

        await _cache.RemoveAsync($"workshop:detail:{id}");
        await _cache.RemoveAsync($"workshop:hours:{id}");
        await _cache.RemoveTrackedAsync(NearbyKeySet);
        return Ok(await GetWorkshopDto(id));
    }

    [HttpGet("{id}/working-hours")]
    public async Task<IActionResult> GetWorkingHours(Guid id)
    {
        var cacheKey = $"workshop:hours:{id}";
        var cached = await _cache.GetAsync<List<WorkingHoursDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        if (!await _context.Workshops.AnyAsync(w => w.Id == id))
            throw new KeyNotFoundException("Workshop not found.");

        var workingHours = await _context.WorkshopWorkingHours
            .Where(wh => wh.WorkshopId == id)
            .OrderBy(wh => wh.DayOfWeek)
            .ToListAsync();

        var hours = workingHours.Select(wh => new WorkingHoursDto
        {
            DayOfWeek = (int)wh.DayOfWeek,
            DayName = ClientDayNames[(int)wh.DayOfWeek],
            IsClosed = wh.IsClosed,
            OpenTime = wh.OpenTime.HasValue ? wh.OpenTime.Value.ToString("HH:mm") : null,
            CloseTime = wh.CloseTime.HasValue ? wh.CloseTime.Value.ToString("HH:mm") : null
        }).ToList();

        await _cache.SetAsync(cacheKey, hours, WorkshopCacheDuration);
        return Ok(hours);
    }

    // Branches are additive sub-locations under an already-approved workshop,
    // the same tier as ToggleOpen/SetWorkingHours/photo upload — applied
    // immediately rather than routed through the WorkshopPendingUpdate queue
    // used for core-identity edits (name, description, brands).
    [HttpPost("{id}/branches")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<WorkshopDto>> CreateBranch(
        Guid id, [FromBody] CreateWorkshopBranchRequest request, CancellationToken cancellationToken)
    {
        var workshop = await GetOwnedWorkshopAsync(id, cancellationToken);
        ValidateBranchPhone(request.PhoneNumber);

        _context.WorkshopBranches.Add(new WorkshopBranch
        {
            WorkshopId = workshop.Id,
            Name = request.Name,
            City = request.City,
            Street = request.Street,
            PostalCode = request.PostalCode,
            Landmark = request.Landmark,
            MapsUrl = request.MapsUrl,
            Latitude = request.Latitude,
            Longitude = request.Longitude,
            PhoneNumber = request.PhoneNumber,
            IsActive = true
        });

        await _context.SaveChangesAsync(cancellationToken);
        await InvalidateWorkshopListingCacheAsync(id);
        return Ok(await GetWorkshopDto(id));
    }

    [HttpPut("{id}/branches/{branchId}")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<WorkshopDto>> UpdateBranch(
        Guid id, Guid branchId, [FromBody] UpdateWorkshopBranchRequest request, CancellationToken cancellationToken)
    {
        await GetOwnedWorkshopAsync(id, cancellationToken);
        var branch = await _context.WorkshopBranches
            .FirstOrDefaultAsync(b => b.Id == branchId && b.WorkshopId == id, cancellationToken)
            ?? throw new KeyNotFoundException("Branch not found.");

        if (request.PhoneNumber != null) ValidateBranchPhone(request.PhoneNumber);

        if (request.Name != null) branch.Name = request.Name;
        if (request.City != null) branch.City = request.City;
        if (request.Street != null) branch.Street = request.Street;
        if (request.PostalCode != null) branch.PostalCode = request.PostalCode;
        if (request.Landmark != null) branch.Landmark = request.Landmark;
        if (request.MapsUrl != null) branch.MapsUrl = request.MapsUrl;
        if (request.Latitude.HasValue) branch.Latitude = request.Latitude;
        if (request.Longitude.HasValue) branch.Longitude = request.Longitude;
        if (request.PhoneNumber != null) branch.PhoneNumber = request.PhoneNumber;
        if (request.IsActive.HasValue) branch.IsActive = request.IsActive.Value;

        await _context.SaveChangesAsync(cancellationToken);
        await InvalidateWorkshopListingCacheAsync(id);
        return Ok(await GetWorkshopDto(id));
    }

    [HttpDelete("{id}/branches/{branchId}")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<WorkshopDto>> DeleteBranch(
        Guid id, Guid branchId, CancellationToken cancellationToken)
    {
        await GetOwnedWorkshopAsync(id, cancellationToken);
        var branch = await _context.WorkshopBranches
            .FirstOrDefaultAsync(b => b.Id == branchId && b.WorkshopId == id, cancellationToken)
            ?? throw new KeyNotFoundException("Branch not found.");

        _context.WorkshopBranches.Remove(branch);
        await _context.SaveChangesAsync(cancellationToken);
        await InvalidateWorkshopListingCacheAsync(id);
        return Ok(await GetWorkshopDto(id));
    }

    private static void ValidateBranchPhone(string? phoneNumber)
    {
        if (string.IsNullOrWhiteSpace(phoneNumber)) return;
        if (!EgyptPhoneValidator.IsValid(phoneNumber, PhoneNumberType.MOBILE))
            throw new InvalidOperationException($"'{phoneNumber}' is not a valid mobile number for Egypt.");
    }

    // Easy to forget on new endpoints since they don't inherit UpdateWorkshop's
    // existing invalidation calls — branch changes directly affect nearby-search
    // discoverability, so both key sets must be invalidated alongside the detail cache.
    private async Task InvalidateWorkshopListingCacheAsync(Guid workshopId)
    {
        await _cache.RemoveAsync($"workshop:detail:{workshopId}");
        await _cache.RemoveTrackedAsync(SearchKeySet);
        await _cache.RemoveTrackedAsync(NearbyKeySet);
    }

    private async Task<WorkshopDto> GetWorkshopDto(Guid id)
    {
        var w = await _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.WorkshopBrands).ThenInclude(wb => wb.Brand)
            .Include(w => w.Photos)
            .Include(w => w.WorkingHours)
            .Include(w => w.PhoneNumbers)
            .Include(w => w.Branches)
            .FirstOrDefaultAsync(w => w.Id == id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        string? latestApprovalNotes = null;
        if (w.ApprovalStatus is ApprovalStatus.REJECTED or ApprovalStatus.SUSPENDED or ApprovalStatus.NEEDS_CHANGES)
        {
            latestApprovalNotes = await _context.WorkshopApprovals
                .Where(a => a.WorkshopId == id)
                .OrderByDescending(a => a.CreatedAt)
                .Select(a => a.Notes)
                .FirstOrDefaultAsync();
        }

        return new WorkshopDto
        {
            Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
            Name = w.Name, Description = w.Description,
            City = w.City, Street = w.Street, PostalCode = w.PostalCode, Landmark = w.Landmark, MapsUrl = w.MapsUrl,
            PhoneNumbers = w.PhoneNumbers.Select(p => new WorkshopPhoneNumberDto
            {
                Number = p.Number, Type = p.Type.ToString()
            }).ToList(),
            Latitude = w.Latitude, Longitude = w.Longitude,
            RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
            ApprovalStatus = w.ApprovalStatus.ToString(), LatestApprovalNotes = latestApprovalNotes,
            IsActive = w.IsActive,
            IsOpen = w.IsOpen,
            Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
            ServiceIds = w.WorkshopServices.Select(ws => ws.ServiceId).ToList(),
            Brands = w.WorkshopBrands.Select(wb => wb.Brand.Name).ToList(),
            BrandIds = w.WorkshopBrands.Select(wb => wb.BrandId).ToList(),
            ServesAllBrands = w.ServesAllBrands,
            Photos = w.Photos.Select(p => p.Url).ToList(),
            WorkingHours = w.WorkingHours.OrderBy(wh => wh.DayOfWeek).Select(wh => new WorkingHoursDto
            {
                DayOfWeek = (int)wh.DayOfWeek,
                DayName = ClientDayNames[(int)wh.DayOfWeek],
                IsClosed = wh.IsClosed,
                OpenTime = wh.OpenTime.HasValue ? wh.OpenTime.Value.ToString("HH:mm") : null,
                CloseTime = wh.CloseTime.HasValue ? wh.CloseTime.Value.ToString("HH:mm") : null
            }).ToList(),
            Branches = w.Branches.Select(b => new WorkshopBranchDto
            {
                Id = b.Id, Name = b.Name,
                City = b.City, Street = b.Street, PostalCode = b.PostalCode, Landmark = b.Landmark, MapsUrl = b.MapsUrl,
                Latitude = b.Latitude, Longitude = b.Longitude,
                PhoneNumber = b.PhoneNumber, IsActive = b.IsActive
            }).ToList(),
            CreatedAt = w.CreatedAt, IsAdminFeatured = w.IsAdminFeatured
        };
    }

    private static double GetDistanceKm(double lat1, double lon1, double lat2, double lon2)
    {
        const double R = 6371;
        var dLat = (lat2 - lat1) * Math.PI / 180;
        var dLon = (lon2 - lon1) * Math.PI / 180;
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2) +
                Math.Cos(lat1 * Math.PI / 180) * Math.Cos(lat2 * Math.PI / 180) *
                Math.Sin(dLon / 2) * Math.Sin(dLon / 2);
        return R * 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));
    }

    private async Task<Workshop> GetOwnedWorkshopAsync(Guid id, CancellationToken cancellationToken)
    {
        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.Id == id, cancellationToken)
            ?? throw new KeyNotFoundException("Workshop not found.");

        if (workshop.OwnerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("Access denied.");

        return workshop;
    }

    private void ValidateWorkshopPhoto(IFormFile file)
    {
        if (file == null || file.Length == 0)
            throw new InvalidOperationException("A photo file is required.");

        if (file.Length > MaxWorkshopPhotoBytes)
            throw new InvalidOperationException("Workshop photo must be 5 MB or smaller.");

        if (!AllowedImageContentTypes.Contains(file.ContentType))
            throw new InvalidOperationException("Workshop photo must be a JPEG, PNG, or WebP image.");

        var extension = Path.GetExtension(file.FileName);
        if (string.IsNullOrWhiteSpace(extension) || !AllowedImageExtensions.Contains(extension))
            throw new InvalidOperationException("Workshop photo extension must be .jpg, .jpeg, .png, or .webp.");
    }

    private async Task<string> UploadWorkshopPhotoAsync(
        Workshop workshop,
        IFormFile file,
        Stream stream,
        CancellationToken cancellationToken)
    {
        var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
        var storedFileName = $"{Guid.NewGuid():N}{extension}";
        var uploadRequest = new FileUploadRequest(
            Folder: $"workshops/{workshop.OwnerId:N}/{workshop.Id:N}",
            FileName: storedFileName,
            Content: stream,
            ContentType: file.ContentType);

        return await _storage.UploadFileAsync(uploadRequest, cancellationToken);
    }

    private static MediaAsset CreateWorkshopPhotoAsset(Workshop workshop, IFormFile file, string storageKey) => new()
    {
        Id = Guid.NewGuid(),
        OwnerId = workshop.OwnerId,
        RelatedEntityType = WorkshopEntityType,
        RelatedEntityId = workshop.Id,
        Purpose = WorkshopPhotoPurpose,
        OriginalFileName = Path.GetFileName(file.FileName),
        StorageKey = storageKey,
        ContentType = file.ContentType,
        ByteSize = file.Length,
        AccessToken = CreateAccessToken(),
        IsPrimary = false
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
}
