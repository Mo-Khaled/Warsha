using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Admin;
using Warsha.API.Application.DTOs.Workshop;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin")]
[Authorize(Roles = "ADMIN")]
public class AdminWorkshopController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IAuditService _audit;
    private readonly ICacheService _cache;

    public AdminWorkshopController(
        WarshaDbContext context,
        ICurrentUserService currentUser,
        IAuditService audit,
        ICacheService cache)
    {
        _context = context;
        _currentUser = currentUser;
        _audit = audit;
        _cache = cache;
    }

    private async Task InvalidateWorkshopCacheAsync(Guid id)
    {
        await _cache.RemoveAsync($"workshop:detail:{id}");
        await _cache.RemoveTrackedAsync(WorkshopController.SearchKeySet);
        await _cache.RemoveTrackedAsync(WorkshopController.NearbyKeySet);
    }

    [HttpGet("workshops")]
    public async Task<ActionResult<List<WorkshopDto>>> ListWorkshops(
        [FromQuery] int page = 1, [FromQuery] int pageSize = 20)
    {
        var query = _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.WorkshopBrands).ThenInclude(wb => wb.Brand)
            .Include(w => w.Photos)
            .Include(w => w.PhoneNumbers)
            .Include(w => w.Branches)
            .OrderByDescending(w => w.CreatedAt);

        var totalCount = await query.CountAsync();

        var workshops = await query
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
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
                CreatedAt = w.CreatedAt, IsAdminFeatured = w.IsAdminFeatured
            }).ToListAsync();

        Response.Headers["X-Total-Count"] = totalCount.ToString();
        return Ok(workshops);
    }

    [HttpGet("workshops/{id}")]
    public async Task<ActionResult<WorkshopDto>> GetWorkshop(Guid id) =>
        Ok(await WorkshopDtoMapper.MapAsync(_context, id));

    [HttpGet("workshops/pending")]
    public async Task<ActionResult<List<WorkshopDto>>> ListPendingWorkshops()
    {
        var workshops = await _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.PhoneNumbers)
            .Where(w => w.ApprovalStatus == ApprovalStatus.PENDING)
            .OrderBy(w => w.CreatedAt)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description,
                City = w.City, Street = w.Street, PostalCode = w.PostalCode, Landmark = w.Landmark, MapsUrl = w.MapsUrl,
                PhoneNumbers = w.PhoneNumbers.Select(p => new WorkshopPhoneNumberDto
                {
                    Number = p.Number, Type = p.Type.ToString()
                }).ToList(),
                ApprovalStatus = w.ApprovalStatus.ToString(),
                IsActive = w.IsActive, CreatedAt = w.CreatedAt
            }).ToListAsync();
        return Ok(workshops);
    }

    [HttpPost("workshops/{id}/approve")]
    public async Task<IActionResult> ApproveWorkshop(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.APPROVED;
        workshop.IsActive = true;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.APPROVED
        });

        _context.Notifications.Add(new Notification
        {
            UserId = workshop.OwnerId, Type = NotificationType.SYSTEM,
            Title = "Workshop Approved", Message = "Your workshop has been approved and is now visible."
        });

        await _context.SaveChangesAsync();
        await InvalidateWorkshopCacheAsync(id);
        await _audit.LogAsync("ApproveWorkshop", "Workshop", id);
        return NoContent();
    }

    [HttpPost("workshops/{id}/reject")]
    public async Task<IActionResult> RejectWorkshop(Guid id, [FromBody] RejectWorkshopRequest? request)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.REJECTED;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.REJECTED, Notes = request?.Notes
        });

        _context.Notifications.Add(new Notification
        {
            UserId = workshop.OwnerId, Type = NotificationType.SYSTEM,
            Title = "Workshop Rejected", Message = request?.Notes ?? "Your workshop registration has been rejected."
        });

        await _context.SaveChangesAsync();
        await InvalidateWorkshopCacheAsync(id);
        await _audit.LogAsync("RejectWorkshop", "Workshop", id, request?.Notes);
        return NoContent();
    }

    [HttpPost("workshops/{id}/request-changes")]
    public async Task<IActionResult> RequestWorkshopChanges(Guid id, [FromBody] RequestWorkshopChangesRequest request)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.NEEDS_CHANGES;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.NEEDS_CHANGES, Notes = request.Notes
        });

        _context.Notifications.Add(new Notification
        {
            UserId = workshop.OwnerId, Type = NotificationType.SYSTEM,
            Title = "Changes Requested", Message = request.Notes
        });

        await _context.SaveChangesAsync();
        await InvalidateWorkshopCacheAsync(id);
        await _audit.LogAsync("RequestWorkshopChanges", "Workshop", id, request.Notes);
        return NoContent();
    }

    [HttpPost("workshops/{id}/suspend")]
    public async Task<IActionResult> SuspendWorkshop(Guid id, [FromBody] RejectWorkshopRequest? request)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.SUSPENDED;
        workshop.IsActive = false;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.SUSPENDED, Notes = request?.Notes
        });

        await _context.SaveChangesAsync();
        await InvalidateWorkshopCacheAsync(id);
        await _audit.LogAsync("SuspendWorkshop", "Workshop", id, request?.Notes);
        return NoContent();
    }

    [HttpPost("workshops/{id}/restore")]
    public async Task<IActionResult> RestoreWorkshop(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.APPROVED;
        workshop.IsActive = true;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.APPROVED, Notes = "Restored"
        });

        await _context.SaveChangesAsync();
        await InvalidateWorkshopCacheAsync(id);
        return NoContent();
    }

    [HttpPost("workshops/{id}/toggle-featured")]
    public async Task<IActionResult> ToggleFeatured(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.IsAdminFeatured = !workshop.IsAdminFeatured;

        await _context.SaveChangesAsync();
        await InvalidateWorkshopCacheAsync(id);
        await _audit.LogAsync("ToggleFeaturedWorkshop", "Workshop", id, workshop.IsAdminFeatured.ToString());
        return Ok(new { workshop.IsAdminFeatured });
    }

    [HttpGet("workshops/pending-updates")]
    public async Task<IActionResult> ListPendingUpdates()
    {
        var updates = await _context.WorkshopPendingUpdates
            .Include(u => u.Workshop)
            .Where(u => u.Status == ApprovalStatus.PENDING)
            .OrderBy(u => u.CreatedAt)
            .Select(u => new
            {
                u.Id, u.WorkshopId, WorkshopName = u.Workshop.Name,
                u.FieldName, u.OldValue, u.NewValue, u.CreatedAt
            }).ToListAsync();
        return Ok(updates);
    }

    [HttpPost("workshops/pending-updates/{id}/approve")]
    public async Task<IActionResult> ApproveUpdate(Guid id)
    {
        var update = await _context.WorkshopPendingUpdates
            .Include(u => u.Workshop)
            .FirstOrDefaultAsync(u => u.Id == id)
            ?? throw new KeyNotFoundException("Pending update not found.");

        var workshop = update.Workshop;
        switch (update.FieldName)
        {
            case "Name": workshop.Name = update.NewValue!; break;
            case "Description": workshop.Description = update.NewValue; break;
            case "City": workshop.City = update.NewValue; break;
            case "Street": workshop.Street = update.NewValue; break;
            case "PostalCode": workshop.PostalCode = update.NewValue; break;
            case "Landmark": workshop.Landmark = update.NewValue; break;
            case "MapsUrl": workshop.MapsUrl = update.NewValue; break;
            case "Location": ApplyLocationUpdate(workshop, update.NewValue); break;
            case "PhoneNumbers": await ApplyPhoneNumbersUpdateAsync(workshop.Id, workshop.OwnerId, update.NewValue); break;
            case "Brands": await ApplyBrandsUpdateAsync(workshop, update.NewValue); break;
        }

        update.Status = ApprovalStatus.APPROVED;
        await _context.SaveChangesAsync();
        await _cache.RemoveAsync($"workshop:detail:{workshop.Id}");
        await _cache.RemoveTrackedAsync(WorkshopController.SearchKeySet);
        await _cache.RemoveTrackedAsync(WorkshopController.NearbyKeySet);
        return NoContent();
    }

    private static void ApplyLocationUpdate(Workshop workshop, string? newValueJson)
    {
        if (newValueJson == null) return;

        var location = JsonSerializer.Deserialize<WorkshopLocationUpdateDto>(newValueJson);
        workshop.Latitude = location?.Latitude;
        workshop.Longitude = location?.Longitude;
    }

    private async Task ApplyPhoneNumbersUpdateAsync(Guid workshopId, Guid ownerId, string? newValueJson)
    {
        if (newValueJson == null) return;

        var requested = JsonSerializer.Deserialize<List<WorkshopPhoneNumberDto>>(newValueJson)
            ?? new List<WorkshopPhoneNumberDto>();

        // Data may have shifted between the owner submitting this update and
        // an admin approving it (e.g. another workshop grabbed one of these
        // numbers in the meantime) — re-check uniqueness at approval time
        // rather than silently creating a duplicate.
        await EnsurePhoneNumbersAreUniqueAsync(requested.Select(p => p.Number), workshopId, ownerId);

        var existing = await _context.WorkshopPhoneNumbers
            .Where(p => p.WorkshopId == workshopId).ToListAsync();
        _context.WorkshopPhoneNumbers.RemoveRange(existing);

        foreach (var phone in requested)
        {
            _context.WorkshopPhoneNumbers.Add(new WorkshopPhoneNumber
            {
                WorkshopId = workshopId,
                Number = phone.Number,
                Type = Enum.Parse<PhoneNumberType>(phone.Type)
            });
        }
    }

    // Mirrors WorkshopController.EnsurePhoneNumbersAreUniqueAsync, but takes
    // the target workshop's owner explicitly since the caller here is the
    // approving admin, not the workshop owner.
    private async Task EnsurePhoneNumbersAreUniqueAsync(IEnumerable<string> numbers, Guid currentWorkshopId, Guid ownerId)
    {
        var normalizedSubmitted = numbers.Select(NormalizePhoneForComparison).ToList();

        var otherWorkshopNumbers = await _context.WorkshopPhoneNumbers
            .Where(p => p.WorkshopId != currentWorkshopId)
            .Select(p => p.Number)
            .ToListAsync();

        if (otherWorkshopNumbers.Any(existing => normalizedSubmitted.Contains(NormalizePhoneForComparison(existing))))
            throw new InvalidOperationException("One of these phone numbers is already registered to another workshop.");

        var otherUserPhones = await _context.Users
            .Where(u => u.Id != ownerId && u.EmailVerified && u.Phone != null)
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

    private async Task ApplyBrandsUpdateAsync(Workshop workshop, string? newValueJson)
    {
        if (newValueJson == null) return;

        var requested = JsonSerializer.Deserialize<WorkshopBrandsUpdateDto>(newValueJson)
            ?? new WorkshopBrandsUpdateDto();

        workshop.ServesAllBrands = requested.ServesAllBrands;

        var existing = await _context.WorkshopBrands
            .Where(wb => wb.WorkshopId == workshop.Id).ToListAsync();
        _context.WorkshopBrands.RemoveRange(existing);

        if (!requested.ServesAllBrands)
        {
            foreach (var brandId in requested.BrandIds)
            {
                _context.WorkshopBrands.Add(new WorkshopBrand
                {
                    WorkshopId = workshop.Id,
                    BrandId = brandId
                });
            }
        }
    }

    [HttpPost("workshops/pending-updates/{id}/reject")]
    public async Task<IActionResult> RejectUpdate(Guid id)
    {
        var update = await _context.WorkshopPendingUpdates.FindAsync(id)
            ?? throw new KeyNotFoundException("Pending update not found.");

        update.Status = ApprovalStatus.REJECTED;
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
