using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Admin;
using Warsha.API.Application.DTOs.Notification;
using Warsha.API.Application.DTOs.Review;
using Warsha.API.Application.DTOs.User;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin")]
[Authorize(Roles = "ADMIN")]
public class AdminUserController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly IAuditService _audit;

    public AdminUserController(WarshaDbContext context, IAuditService audit)
    {
        _context = context;
        _audit = audit;
    }

    [HttpGet("users")]
    public async Task<ActionResult<List<UserDto>>> ListUsers(
        [FromQuery] int page = 1, [FromQuery] int pageSize = 20, [FromQuery] bool? pendingDeletion = null)
    {
        var query = _context.Users
            .Include(u => u.Role)
            .Where(u => pendingDeletion != true || u.DeletionRequestedAt != null)
            .OrderByDescending(u => u.CreatedAt);

        var totalCount = await query.CountAsync();

        var users = await query
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(u => new UserDto
            {
                Id = u.Id, Email = u.Email, FullName = u.FullName,
                Phone = u.Phone, ProfileImage = u.ProfileImage,
                Role = u.Role.Name, EmailVerified = u.EmailVerified,
                IsActive = u.IsActive, CreatedAt = u.CreatedAt,
                DeletionRequestedAt = u.DeletionRequestedAt
            }).ToListAsync();

        Response.Headers["X-Total-Count"] = totalCount.ToString();
        return Ok(users);
    }

    [HttpPost("users/{id}/disable")]
    public async Task<IActionResult> DisableUser(Guid id)
    {
        var user = await _context.Users.FindAsync(id)
            ?? throw new KeyNotFoundException("User not found.");
        user.IsActive = false;
        await _context.SaveChangesAsync();
        await _audit.LogAsync("DisableUser", "User", id);
        return NoContent();
    }

    // Finalizes a self-requested account deletion (see UserController.DeleteAccount):
    // the account was only flagged for review, this is what actually deactivates it.
    [HttpPost("users/{id}/approve-deletion")]
    public async Task<IActionResult> ApproveDeletion(Guid id)
    {
        var user = await _context.Users.FindAsync(id)
            ?? throw new KeyNotFoundException("User not found.");
        if (user.DeletionRequestedAt == null)
            throw new InvalidOperationException("This user has no pending deletion request.");
        user.IsActive = false;
        await _context.SaveChangesAsync();
        await _audit.LogAsync("ApproveDeletion", "User", id);
        return NoContent();
    }

    [HttpPost("users/{id}/enable")]
    public async Task<IActionResult> EnableUser(Guid id)
    {
        var user = await _context.Users.FindAsync(id)
            ?? throw new KeyNotFoundException("User not found.");
        user.IsActive = true;
        await _context.SaveChangesAsync();
        await _audit.LogAsync("EnableUser", "User", id);
        return NoContent();
    }

    [HttpGet("reviews")]
    public async Task<ActionResult<List<ReviewDto>>> ListReviews(
        [FromQuery] int page = 1, [FromQuery] int pageSize = 20,
        [FromQuery] Guid? workshopId = null, [FromQuery] int? minRating = null,
        [FromQuery] int? maxRating = null)
    {
        var query = _context.Reviews
            .Include(r => r.Customer)
            .Include(r => r.Workshop)
            .Include(r => r.Reply)
            .AsQueryable();

        if (workshopId.HasValue) query = query.Where(r => r.WorkshopId == workshopId.Value);
        if (minRating.HasValue)  query = query.Where(r => r.Rating >= minRating.Value);
        if (maxRating.HasValue)  query = query.Where(r => r.Rating <= maxRating.Value);

        var total = await query.CountAsync();
        Response.Headers["X-Total-Count"] = total.ToString();

        var reviews = await query
            .OrderByDescending(r => r.CreatedAt)
            .Skip((page - 1) * pageSize).Take(pageSize)
            .Select(r => new ReviewDto
            {
                Id = r.Id, BookingId = r.BookingId, CustomerId = r.CustomerId,
                CustomerName = r.Customer.FullName, WorkshopId = r.WorkshopId, WorkshopName = r.Workshop.Name,
                Rating = r.Rating, Comment = r.Comment,
                Reply = r.Reply == null ? null : new ReviewReplyDto
                {
                    Id = r.Reply.Id, Content = r.Reply.Content, CreatedAt = r.Reply.CreatedAt
                },
                CreatedAt = r.CreatedAt
            }).ToListAsync();

        return Ok(reviews);
    }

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

    [HttpGet("notifications/audience-counts")]
    public async Task<ActionResult<AudienceCountsDto>> GetAudienceCounts()
    {
        var counts = await _context.Users
            .Where(u => u.IsActive)
            .GroupBy(u => 1)
            .Select(g => new AudienceCountsDto
            {
                All = g.Count(),
                Customers = g.Count(u => u.Role.Name == "CUSTOMER"),
                Owners = g.Count(u => u.Role.Name == "WORKSHOP_OWNER")
            })
            .FirstOrDefaultAsync();

        return Ok(counts ?? new AudienceCountsDto());
    }

    [HttpPost("notifications/broadcast")]
    public async Task<IActionResult> BroadcastNotification([FromBody] BroadcastRequest request)
    {
        var userIds = await AudienceQuery(request.Audience)
            .Select(u => u.Id)
            .ToListAsync();

        foreach (var userId in userIds)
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
        return Ok(new { recipientCount = userIds.Count });
    }

    private IQueryable<User> AudienceQuery(string audience)
    {
        var activeUsers = _context.Users.Where(u => u.IsActive);
        return audience.ToUpperInvariant() switch
        {
            "ALL" => activeUsers,
            "CUSTOMERS" => activeUsers.Where(u => u.Role.Name == "CUSTOMER"),
            "OWNERS" => activeUsers.Where(u => u.Role.Name == "WORKSHOP_OWNER"),
            _ => throw new InvalidOperationException($"Unknown audience '{audience}'.")
        };
    }
}
