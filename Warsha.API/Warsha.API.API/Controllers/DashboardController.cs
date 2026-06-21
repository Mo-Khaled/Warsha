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

    public DashboardController(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    [HttpGet("customer")]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<IActionResult> CustomerDashboard()
    {
        var userId = _currentUser.UserId;

        var vehiclesCount = await _context.Vehicles.CountAsync(v => v.OwnerId == userId);
        var upcomingBookings = await _context.Bookings
            .CountAsync(b => b.CustomerId == userId && (b.Status == BookingStatus.PENDING || b.Status == BookingStatus.CONFIRMED));
        var unreadNotifications = await _context.Notifications
            .CountAsync(n => n.UserId == userId && !n.IsRead);
        var remindersCount = await _context.Reminders
            .Include(r => r.Vehicle)
            .CountAsync(r => r.Vehicle.OwnerId == userId && !r.IsCompleted);

        return Ok(new
        {
            VehiclesCount = vehiclesCount,
            UpcomingBookings = upcomingBookings,
            UnreadNotifications = unreadNotifications,
            ServiceReminders = remindersCount
        });
    }

    [HttpGet("workshop")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> WorkshopDashboard()
    {
        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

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

        return Ok(new
        {
            TodaysBookings = todaysBookings,
            ActiveJobs = activeJobs,
            TotalCustomers = totalCustomers,
            RatingAverage = workshop.RatingAverage,
            ReviewCount = workshop.ReviewCount,
            RecentReviews = recentReviews
        });
    }
}
