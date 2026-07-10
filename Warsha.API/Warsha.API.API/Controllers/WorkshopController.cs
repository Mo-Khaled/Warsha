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

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class WorkshopController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly ICacheService _cache;
    private static readonly TimeSpan WorkshopCacheDuration = TimeSpan.FromMinutes(10);
    private static readonly TimeSpan WorkshopListCacheDuration = TimeSpan.FromMinutes(3);
    internal const string SearchKeySet = "workshop:search:keys";
    internal const string NearbyKeySet = "workshop:nearby:keys";

    public WorkshopController(WarshaDbContext context, ICurrentUserService currentUser, ICacheService cache)
    {
        _context = context;
        _currentUser = currentUser;
        _cache = cache;
    }

    [HttpPost]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<WorkshopDto>> Create([FromBody] CreateWorkshopRequest request)
    {

        if (await _context.Workshops.AnyAsync(w => w.OwnerId == _currentUser.UserId))
            throw new InvalidOperationException("You already have a workshop.");

        ValidatePhoneNumbers(request.PhoneNumbers);

        var workshop = new Workshop
        {
            OwnerId = _currentUser.UserId,
            Name = request.Name,
            Description = request.Description,
            City = request.City,
            Street = request.Street,
            PostalCode = request.PostalCode,
            Landmark = request.Landmark,
            Latitude = request.Latitude,
            Longitude = request.Longitude,
            ApprovalStatus = ApprovalStatus.PENDING,
            IsActive = true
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

        if (request.PhoneNumbers != null)
        {
            ValidatePhoneNumbers(request.PhoneNumbers);

            var currentPhones = await _context.WorkshopPhoneNumbers
                .Where(p => p.WorkshopId == workshop.Id)
                .Select(p => new WorkshopPhoneNumberDto { Number = p.Number, Type = p.Type.ToString() })
                .ToListAsync();

            AddPendingUpdate(
                workshop.Id, "PhoneNumbers",
                JsonSerializer.Serialize(currentPhones),
                JsonSerializer.Serialize(request.PhoneNumbers));
        }

        await _context.SaveChangesAsync();

        await _cache.RemoveAsync($"workshop:detail:{id}");
        return Ok(new { message = "Update submitted for admin approval." });
    }

    [HttpGet("search")]
    public async Task<ActionResult<List<WorkshopDto>>> SearchWorkshops(
        [FromQuery] string? query, [FromQuery] string? category)
    {
        var cacheKey = $"workshop:search:{query ?? "all"}:{category ?? "all"}";
        var cached = await _cache.GetAsync<List<WorkshopDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var workshops = _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.Photos)
            .Include(w => w.PhoneNumbers)
            .Where(w => w.ApprovalStatus == ApprovalStatus.APPROVED && w.IsActive);

        if (!string.IsNullOrWhiteSpace(query))
            workshops = workshops.Where(w => w.Name.Contains(query));

        if (!string.IsNullOrWhiteSpace(category))
            workshops = workshops.Where(w => w.WorkshopServices.Any(ws => ws.Service.Name == category));

        var result = await workshops
            .OrderByDescending(w => w.Owner.Subscriptions
                .Any(s => s.Status == SubscriptionStatus.ACTIVE && s.Plan.AllowPriorityListing && s.EndDate > DateTime.UtcNow))
            .ThenByDescending(w => w.RatingAverage)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description,
                City = w.City, Street = w.Street, PostalCode = w.PostalCode, Landmark = w.Landmark,
                PhoneNumbers = w.PhoneNumbers.Select(p => new WorkshopPhoneNumberDto
                {
                    Number = p.Number, Type = p.Type.ToString()
                }).ToList(),
                Latitude = w.Latitude, Longitude = w.Longitude,
                RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
                ApprovalStatus = w.ApprovalStatus.ToString(), IsActive = w.IsActive, IsOpen = w.IsOpen,
                Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
                Photos = w.Photos.Select(p => p.Url).ToList(),
                CreatedAt = w.CreatedAt,
                IsPremium = w.Owner.Subscriptions.Any(s => s.Status == SubscriptionStatus.ACTIVE && s.EndDate > DateTime.UtcNow && s.Plan.Tier == SubscriptionTier.PREMIUM),
                IsFeatured = w.Owner.Subscriptions.Any(s => s.Status == SubscriptionStatus.ACTIVE && s.EndDate > DateTime.UtcNow && s.Plan.AllowFeaturedBadge)
            }).ToListAsync();

        await _cache.SetAsync(cacheKey, result, WorkshopListCacheDuration);
        await _cache.TrackKeyAsync(SearchKeySet, cacheKey, WorkshopListCacheDuration);
        return Ok(result);
    }

    [HttpGet("nearby")]
    public async Task<ActionResult<List<WorkshopDto>>> NearbyWorkshops(
        [FromQuery] double latitude, [FromQuery] double longitude, [FromQuery] double radiusKm = 10)
    {
        var cacheKey = $"workshop:nearby:{latitude:F4}:{longitude:F4}:{radiusKm}";
        var cached = await _cache.GetAsync<List<WorkshopDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var workshops = await _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.Photos)
            .Include(w => w.WorkingHours)
            .Include(w => w.PhoneNumbers)
            .Where(w => w.ApprovalStatus == ApprovalStatus.APPROVED && w.IsActive
                && w.Latitude.HasValue && w.Longitude.HasValue)
            .ToListAsync();

        var nearby = workshops
            .Where(w => GetDistanceKm(latitude, longitude, w.Latitude!.Value, w.Longitude!.Value) <= radiusKm)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description,
                City = w.City, Street = w.Street, PostalCode = w.PostalCode, Landmark = w.Landmark,
                PhoneNumbers = w.PhoneNumbers.Select(p => new WorkshopPhoneNumberDto
                {
                    Number = p.Number, Type = p.Type.ToString()
                }).ToList(),
                Latitude = w.Latitude, Longitude = w.Longitude,
                RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
                ApprovalStatus = w.ApprovalStatus.ToString(), IsActive = w.IsActive, IsOpen = w.IsOpen,
                Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
                Photos = w.Photos.Select(p => p.Url).ToList(),
                WorkingHours = w.WorkingHours.OrderBy(wh => wh.DayOfWeek).Select(wh => new WorkingHoursDto
                {
                    DayOfWeek = (int)wh.DayOfWeek,
                    DayName = wh.DayOfWeek.ToString(),
                    IsClosed = wh.IsClosed,
                    OpenTime = wh.OpenTime.HasValue ? wh.OpenTime.Value.ToString("HH:mm") : null,
                    CloseTime = wh.CloseTime.HasValue ? wh.CloseTime.Value.ToString("HH:mm") : null
                }).ToList(),
                CreatedAt = w.CreatedAt
            }).ToList();

        await _cache.SetAsync(cacheKey, nearby, WorkshopListCacheDuration);
        await _cache.TrackKeyAsync(NearbyKeySet, cacheKey, WorkshopListCacheDuration);
        return Ok(nearby);
    }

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

    private static void ValidatePhoneNumbers(List<WorkshopPhoneNumberRequest> phoneNumbers)
    {
        foreach (var phone in phoneNumbers)
        {
            if (!Enum.TryParse<PhoneNumberType>(phone.Type, out var type))
                throw new ArgumentException($"Invalid phone number type: {phone.Type}");

            if (!EgyptPhoneValidator.IsValid(phone.Number, type))
                throw new ArgumentException($"'{phone.Number}' is not a valid {phone.Type} number for Egypt.");
        }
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

        var hours = await _context.WorkshopWorkingHours
            .Where(wh => wh.WorkshopId == id)
            .OrderBy(wh => wh.DayOfWeek)
            .Select(wh => new WorkingHoursDto
            {
                DayOfWeek = (int)wh.DayOfWeek,
                DayName = wh.DayOfWeek.ToString(),
                IsClosed = wh.IsClosed,
                OpenTime = wh.OpenTime.HasValue ? wh.OpenTime.Value.ToString("HH:mm") : null,
                CloseTime = wh.CloseTime.HasValue ? wh.CloseTime.Value.ToString("HH:mm") : null
            }).ToListAsync();

        await _cache.SetAsync(cacheKey, hours, WorkshopCacheDuration);
        return Ok(hours);
    }

    private async Task<WorkshopDto> GetWorkshopDto(Guid id)
    {
        var w = await _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.Photos)
            .Include(w => w.WorkingHours)
            .Include(w => w.PhoneNumbers)
            .FirstOrDefaultAsync(w => w.Id == id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        string? latestApprovalNotes = null;
        if (w.ApprovalStatus is ApprovalStatus.REJECTED or ApprovalStatus.SUSPENDED)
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
            City = w.City, Street = w.Street, PostalCode = w.PostalCode, Landmark = w.Landmark,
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
            Photos = w.Photos.Select(p => p.Url).ToList(),
            WorkingHours = w.WorkingHours.OrderBy(wh => wh.DayOfWeek).Select(wh => new WorkingHoursDto
            {
                DayOfWeek = (int)wh.DayOfWeek,
                DayName = wh.DayOfWeek.ToString(),
                IsClosed = wh.IsClosed,
                OpenTime = wh.OpenTime.HasValue ? wh.OpenTime.Value.ToString("HH:mm") : null,
                CloseTime = wh.CloseTime.HasValue ? wh.CloseTime.Value.ToString("HH:mm") : null
            }).ToList(),
            CreatedAt = w.CreatedAt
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
}
