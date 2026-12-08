using Warsha.API.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Review;
using Warsha.API.Application.Exceptions;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ReviewController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly ICacheService _cache;

    public ReviewController(WarshaDbContext context, ICurrentUserService currentUser, ICacheService cache)
    {
        _context = context;
        _currentUser = currentUser;
        _cache = cache;
    }

    [HttpPost]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<ActionResult<ReviewDto>> Create([FromBody] CreateReviewRequest request)
    {
        if (request.Rating < 1 || request.Rating > 5)
            throw new InvalidOperationException("Rating must be between 1 and 5.");

        var booking = await _context.Bookings.FindAsync(request.BookingId)
            ?? throw new KeyNotFoundException("Booking not found.");

        if (booking.CustomerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("You can only review your own bookings.");

        if (!await CanReviewAsync(booking))
            throw new ApiException(400, ApiErrorCodes.ReviewNotAllowedYet,
                "You can review once the job is done, or a few days after the booking date.");

        if (await _context.Reviews.AnyAsync(r => r.BookingId == request.BookingId))
            throw new InvalidOperationException("This booking already has a review.");

        var review = new Review
        {
            BookingId = request.BookingId,
            CustomerId = _currentUser.UserId,
            WorkshopId = booking.WorkshopId,
            Rating = request.Rating,
            Comment = request.Comment
        };

        _context.Reviews.Add(review);
        await _context.SaveChangesAsync();

        await RecalculateWorkshopRating(booking.WorkshopId);

        await _cache.RemoveAsync($"review:workshop:{booking.WorkshopId}");
        await _cache.RemoveAsync($"workshop:detail:{booking.WorkshopId}");
        await _cache.RemoveByPrefixAsync($"dashboard:workshop:{booking.WorkshopId}");

        return Ok(await GetReviewDto(review.Id));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<ReviewDto>> GetReview(Guid id)
    {
        return Ok(await GetReviewDto(id));
    }

    [HttpGet("my")]
    public async Task<ActionResult<List<ReviewDto>>> MyReviews()
    {
        var reviews = await ReviewQuery()
            .Where(r => r.CustomerId == _currentUser.UserId)
            .ToListAsync();
        return Ok(reviews);
    }

    [HttpGet("workshop/{workshopId}")]
    public async Task<ActionResult<List<ReviewDto>>> WorkshopReviews(Guid workshopId)
    {
        var reviews = await _cache.GetOrSetAsync($"review:workshop:{workshopId}",
            () => ReviewQuery().Where(r => r.WorkshopId == workshopId).ToListAsync(),
            TimeSpan.FromMinutes(5));
        return Ok(reviews);
    }

    [HttpPost("{id}/reply")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> Reply(Guid id, [FromBody] CreateReviewReplyRequest request)
    {
        ContactInfoFilter.EnsureNone(request.Content);
        var review = await _context.Reviews.FindAsync(id)
            ?? throw new KeyNotFoundException("Review not found.");

        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new UnauthorizedAccessException("Only workshop owners can reply.");

        if (review.WorkshopId != workshop.Id)
            throw new UnauthorizedAccessException("Access denied.");

        if (await _context.ReviewReplies.AnyAsync(r => r.ReviewId == id))
            throw new InvalidOperationException("This review already has a reply.");

        _context.ReviewReplies.Add(new ReviewReply { ReviewId = id, Content = request.Content });
        await _context.SaveChangesAsync();

        await _cache.RemoveAsync($"review:workshop:{review.WorkshopId}");
        return NoContent();
    }

    /// <summary>Days after the booking date a confirmed booking can be reviewed without being completed.</summary>
    public const int ReviewGraceDays = 3;

    // Completed jobs can be reviewed. So can a confirmed booking a few days
    // past its date that the workshop never closed: otherwise a workshop
    // could block a bad review by leaving the job open.
    private async Task<bool> CanReviewAsync(Booking booking)
    {
        if (booking.Status == BookingStatus.COMPLETED) return true;
        if (booking.Status != BookingStatus.CONFIRMED) return false;
        var cutoff = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(-ReviewGraceDays);
        if (booking.BookingDate > cutoff) return false;
        return !await _context.Jobs.AnyAsync(j => j.BookingId == booking.Id && j.Status == JobStatus.CANCELLED);
    }

    // One voice per customer: only each customer's latest review counts
    // towards the average, so a second account booking the same workshop
    // again and again can't pile up five-star ratings.
    private async Task RecalculateWorkshopRating(Guid workshopId)
    {
        var workshop = await _context.Workshops.FindAsync(workshopId);
        if (workshop == null) return;

        var reviews = await _context.Reviews.Where(r => r.WorkshopId == workshopId)
            .Select(r => new { r.CustomerId, r.Rating, r.CreatedAt }).ToListAsync();
        var latest = reviews.GroupBy(r => r.CustomerId)
            .Select(g => g.OrderByDescending(r => r.CreatedAt).First().Rating).ToList();
        workshop.ReviewCount = reviews.Count;
        workshop.RatingAverage = latest.Count > 0 ? latest.Average() : 0;
        await _context.SaveChangesAsync();
    }

    private IQueryable<ReviewDto> ReviewQuery() => _context.Reviews
        .Include(r => r.Customer).Include(r => r.Reply)
        .OrderByDescending(r => r.CreatedAt)
        .Select(r => new ReviewDto
        {
            Id = r.Id, BookingId = r.BookingId,
            CustomerId = r.CustomerId, CustomerName = r.Customer.FullName,
            WorkshopId = r.WorkshopId, Rating = r.Rating, Comment = r.Comment,
            Reply = r.Reply != null ? new ReviewReplyDto { Id = r.Reply.Id, Content = r.Reply.Content, CreatedAt = r.Reply.CreatedAt } : null,
            CreatedAt = r.CreatedAt
        });

    private async Task<ReviewDto> GetReviewDto(Guid id) =>
        await ReviewQuery().FirstOrDefaultAsync(r => r.Id == id)
        ?? throw new KeyNotFoundException("Review not found.");
}
