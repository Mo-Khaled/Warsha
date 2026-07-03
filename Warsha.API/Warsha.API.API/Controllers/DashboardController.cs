using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class DashboardController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly ICacheService _cache;
    private static readonly TimeSpan DashboardCacheDuration = TimeSpan.FromMinutes(2);

    public DashboardController(WarshaDbContext context, ICurrentUserService currentUser, ICacheService cache)
    {
        _context = context;
        _currentUser = currentUser;
        _cache = cache;
    }

    [HttpGet("customer")]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<IActionResult> CustomerDashboard()
    {
        var userId = _currentUser.UserId;
        var cacheKey = $"dashboard:customer:{userId}";
        var cached = await _cache.GetAsync<object>(cacheKey);
        if (cached is not null) return Ok(cached);

        var vehiclesCount = await _context.Vehicles.CountAsync(v => v.OwnerId == userId);
        var upcomingBookings = await _context.Bookings
            .CountAsync(b => b.CustomerId == userId && (b.Status == BookingStatus.PENDING || b.Status == BookingStatus.CONFIRMED));
        var unreadNotifications = await _context.Notifications
            .CountAsync(n => n.UserId == userId && !n.IsRead);
        var remindersCount = await _context.Reminders
            .Include(r => r.Vehicle)
            .CountAsync(r => r.Vehicle.OwnerId == userId && !r.IsCompleted);

        var result = new
        {
            VehiclesCount = vehiclesCount,
            UpcomingBookings = upcomingBookings,
            UnreadNotifications = unreadNotifications,
            ServiceReminders = remindersCount
        };

        await _cache.SetAsync(cacheKey, result, DashboardCacheDuration);
        return Ok(result);
    }

    [HttpGet("admin")]
    [Authorize(Roles = "ADMIN")]
    public async Task<IActionResult> AdminDashboard()
    {
        const string cacheKey = "dashboard:admin";
        var cached = await _cache.GetAsync<object>(cacheKey);
        if (cached is not null) return Ok(cached);

        var totalUsers       = await _context.Users.CountAsync();
        var totalWorkshops   = await _context.Workshops.CountAsync();
        var pendingApprovals = await _context.Workshops.CountAsync(w => w.ApprovalStatus == ApprovalStatus.PENDING);
        var pendingUpdates   = await _context.WorkshopPendingUpdates.CountAsync(u => u.Status == ApprovalStatus.PENDING);
        var activeBookings   = await _context.Bookings.CountAsync(b =>
            b.Status == BookingStatus.PENDING || b.Status == BookingStatus.CONFIRMED);
        var totalReviews     = await _context.Reviews.CountAsync();

        var result = new
        {
            TotalUsers       = totalUsers,
            TotalWorkshops   = totalWorkshops,
            PendingApprovals = pendingApprovals,
            PendingUpdates   = pendingUpdates,
            ActiveBookings   = activeBookings,
            TotalReviews     = totalReviews,
        };

        await _cache.SetAsync(cacheKey, result, DashboardCacheDuration);
        return Ok(result);
    }

    [HttpGet("workshop")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> WorkshopDashboard()
    {
        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var cacheKey = $"dashboard:workshop:{workshop.Id}";
        var cached = await _cache.GetAsync<object>(cacheKey);
        if (cached is not null) return Ok(cached);

        var today = DateOnly.FromDateTime(DateTime.UtcNow);

        var todaysBookings = await _context.Bookings
            .CountAsync(b => b.WorkshopId == workshop.Id && b.BookingDate == today);
        var activeJobs = await _context.Jobs
            .CountAsync(j => j.WorkshopId == workshop.Id && (j.Status == JobStatus.WAITING || j.Status == JobStatus.IN_PROGRESS));
        var totalCustomers = await _context.Bookings
            .Where(b => b.WorkshopId == workshop.Id)
            .Select(b => b.CustomerId).Distinct().CountAsync();
        var recentReviews = await _context.Reviews
            .Where(r => r.WorkshopId == workshop.Id)
            .OrderByDescending(r => r.CreatedAt).Take(5)
            .Select(r => new { r.Rating, r.Comment, r.CreatedAt })
            .ToListAsync();

        var result = new
        {
            TodaysBookings = todaysBookings,
            ActiveJobs = activeJobs,
            TotalCustomers = totalCustomers,
            RatingAverage = workshop.RatingAverage,
            ReviewCount = workshop.ReviewCount,
            RecentReviews = recentReviews
        };

        await _cache.SetAsync(cacheKey, result, DashboardCacheDuration);
        return Ok(result);
    }
}
