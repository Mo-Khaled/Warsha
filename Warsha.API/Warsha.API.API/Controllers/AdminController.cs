using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Notification;
using Warsha.API.Application.DTOs.User;
using Warsha.API.Application.DTOs.Workshop;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "ADMIN")]
public class AdminController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public AdminController(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    // Workshop Administration

    [HttpGet("workshops")]
    public async Task<ActionResult<List<WorkshopDto>>> ListWorkshops()
    {
        var workshops = await _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.Photos)
            .OrderByDescending(w => w.CreatedAt)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description, Phone = w.Phone,
                Address = w.Address, Latitude = w.Latitude, Longitude = w.Longitude,
                RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
                ApprovalStatus = w.ApprovalStatus.ToString(), IsActive = w.IsActive,
                Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
                Photos = w.Photos.Select(p => p.Url).ToList(),
                CreatedAt = w.CreatedAt
            }).ToListAsync();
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
        return NoContent();
    }

    [HttpPost("workshops/{id}/reject")]
    public async Task<IActionResult> RejectWorkshop(Guid id, [FromBody] string? notes)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.REJECTED;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.REJECTED, Notes = notes
        });

        _context.Notifications.Add(new Notification
        {
            UserId = workshop.OwnerId, Type = NotificationType.SYSTEM,
            Title = "Workshop Rejected", Message = notes ?? "Your workshop registration has been rejected."
        });

        await _context.SaveChangesAsync();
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
        return NoContent();
    }

    // Workshop Pending Updates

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

    // User Administration

    [HttpGet("users")]
    public async Task<ActionResult<List<UserDto>>> ListUsers()
    {
        var users = await _context.Users
            .Include(u => u.Role)
            .OrderByDescending(u => u.CreatedAt)
            .Select(u => new UserDto
            {
                Id = u.Id, Email = u.Email, FullName = u.FullName,
                Phone = u.Phone, ProfileImage = u.ProfileImage,
                Role = u.Role.Name, IsActive = u.IsActive, CreatedAt = u.CreatedAt
            }).ToListAsync();
        return Ok(users);
    }

    [HttpPost("users/{id}/disable")]
    public async Task<IActionResult> DisableUser(Guid id)
    {
        var user = await _context.Users.FindAsync(id)
            ?? throw new KeyNotFoundException("User not found.");
        user.IsActive = false;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("users/{id}/enable")]
    public async Task<IActionResult> EnableUser(Guid id)
    {
        var user = await _context.Users.FindAsync(id)
            ?? throw new KeyNotFoundException("User not found.");
        user.IsActive = true;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // Review Administration

    [HttpDelete("reviews/{id}")]
    public async Task<IActionResult> DeleteReview(Guid id)
    {
        var review = await _context.Reviews.FindAsync(id)
            ?? throw new KeyNotFoundException("Review not found.");

        var workshopId = review.WorkshopId;
        _context.Reviews.Remove(review);
        await _context.SaveChangesAsync();

        var workshop = await _context.Workshops.FindAsync(workshopId);
        if (workshop != null)
        {
            var reviews = await _context.Reviews.Where(r => r.WorkshopId == workshopId).ToListAsync();
            workshop.ReviewCount = reviews.Count;
            workshop.RatingAverage = reviews.Count > 0 ? reviews.Average(r => r.Rating) : 0;
            await _context.SaveChangesAsync();
        }

        return NoContent();
    }

    // Broadcast Notification

    [HttpPost("notifications/broadcast")]
    public async Task<IActionResult> BroadcastNotification([FromBody] BroadcastRequest request)
    {
        var users = await _context.Users.Where(u => u.IsActive).Select(u => u.Id).ToListAsync();

        foreach (var userId in users)
        {
            _context.Notifications.Add(new Notification
            {
                UserId = userId,
                Type = Enum.TryParse<NotificationType>(request.Type, true, out var type) ? type : NotificationType.SYSTEM,
                Title = request.Title,
                Message = request.Message
            });
        }

        await _context.SaveChangesAsync();
        return NoContent();
    }
}

public class BroadcastRequest
{
    public string Type { get; set; } = "SYSTEM";
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
}
