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
            .Include(w => w.Photos)
            .OrderByDescending(w => w.CreatedAt);

        var totalCount = await query.CountAsync();

        var workshops = await query
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description, Phone = w.Phone,
                Address = w.Address, Latitude = w.Latitude, Longitude = w.Longitude,
                RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
                ApprovalStatus = w.ApprovalStatus.ToString(), IsActive = w.IsActive, IsOpen = w.IsOpen,
                Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
                Photos = w.Photos.Select(p => p.Url).ToList(),
                CreatedAt = w.CreatedAt
            }).ToListAsync();

        Response.Headers["X-Total-Count"] = totalCount.ToString();
        return Ok(workshops);
    }

    [HttpGet("workshops/pending")]
    public async Task<ActionResult<List<WorkshopDto>>> ListPendingWorkshops()
    {
        var workshops = await _context.Workshops
            .Include(w => w.Owner)
            .Where(w => w.ApprovalStatus == ApprovalStatus.PENDING)
            .OrderBy(w => w.CreatedAt)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description, Phone = w.Phone,
                Address = w.Address, ApprovalStatus = w.ApprovalStatus.ToString(),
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

    [HttpPost("workshops/{id}/suspend")]
    public async Task<IActionResult> SuspendWorkshop(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.SUSPENDED;
        workshop.IsActive = false;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.SUSPENDED
        });

        await _context.SaveChangesAsync();
        await InvalidateWorkshopCacheAsync(id);
        await _audit.LogAsync("SuspendWorkshop", "Workshop", id);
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
            case "Phone": workshop.Phone = update.NewValue; break;
            case "Address": workshop.Address = update.NewValue; break;
        }

        update.Status = ApprovalStatus.APPROVED;
        await _context.SaveChangesAsync();
        await _cache.RemoveAsync($"workshop:detail:{workshop.Id}");
        await _cache.RemoveTrackedAsync(WorkshopController.SearchKeySet);
        return NoContent();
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
