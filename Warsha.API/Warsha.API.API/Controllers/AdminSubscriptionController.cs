using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Admin;
using Warsha.API.Application.DTOs.Subscription;
using static Warsha.API.Application.DTOs.Subscription.SubscriptionMappings;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin")]
[Authorize(Roles = "ADMIN")]
public class AdminSubscriptionController : ControllerBase
{
    private readonly WarshaDbContext _context;

    public AdminSubscriptionController(WarshaDbContext context)
    {
        _context = context;
    }

    [HttpGet("subscriptions/stats")]
    public async Task<ActionResult<AdminSubscriptionStatsDto>> GetStats()
    {
        var now = DateTime.UtcNow;
        var monthStart = new DateTime(now.Year, now.Month, 1, 0, 0, 0, DateTimeKind.Utc);

        var activeQuery = _context.UserSubscriptions
            .IgnoreQueryFilters()
            .Where(s => s.Status == SubscriptionStatus.ACTIVE);

        var activeCount = await activeQuery.CountAsync();

        var revenueEgp = await _context.PaymentTransactions
            .Where(t => t.Status == PaymentStatus.COMPLETED && t.PaidAt >= monthStart)
            .SumAsync(t => t.AmountEgp);

        var revenueUsd = await _context.PaymentTransactions
            .Where(t => t.Status == PaymentStatus.COMPLETED && t.PaidAt >= monthStart && t.Currency == "USD")
            .SumAsync(t => t.AmountUsd ?? 0);

        var byGateway = await activeQuery
            .Where(s => s.Gateway != null)
            .GroupBy(s => s.Gateway!.Value)
            .Select(g => new { Gateway = g.Key.ToString(), Count = g.Count() })
            .ToDictionaryAsync(g => g.Gateway, g => g.Count);

        var byPlan = await activeQuery
            .GroupBy(s => s.PlanId)
            .Select(g => new { PlanId = g.Key.ToString(), Count = g.Count() })
            .ToDictionaryAsync(g => g.PlanId, g => g.Count);

        var cancelledThisMonth = await _context.UserSubscriptions
            .IgnoreQueryFilters()
            .CountAsync(s => s.CancelledAt >= monthStart);

        return Ok(new AdminSubscriptionStatsDto
        {
            TotalSubscribers = activeCount,
            ActiveSubscriptions = activeCount,
            MonthlyRevenueEgp = revenueEgp,
            MonthlyRevenueUsd = revenueUsd,
            SubscriptionsByGateway = byGateway,
            SubscriptionsByPlan = byPlan,
            CancelledThisMonth = cancelledThisMonth
        });
    }

    [HttpGet("subscriptions")]
    public async Task<ActionResult<List<UserSubscriptionDto>>> GetAllSubscriptions(
        [FromQuery] int page = 1, [FromQuery] string? status = null)
    {
        var query = _context.UserSubscriptions
            .IgnoreQueryFilters()
            .Include(s => s.Plan)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(status) && Enum.TryParse<SubscriptionStatus>(status, true, out var parsedStatus))
            query = query.Where(s => s.Status == parsedStatus);

        var subscriptions = await query
            .OrderByDescending(s => s.CreatedAt)
            .Skip((page - 1) * 20).Take(20)
            .ToListAsync();

        var subs = subscriptions.Select(ToSubscriptionDto).ToList();

        var total = await query.CountAsync();
        Response.Headers.Append("X-Total-Count", total.ToString());

        return Ok(subs);
    }

    [HttpGet("plans")]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetPlans()
    {
        var plans = await _context.SubscriptionPlans.OrderBy(p => p.TargetRole).ThenBy(p => p.Tier).ToListAsync();
        return Ok(plans.Select(ToPlanDto));
    }

    [HttpPost("plans")]
    public async Task<ActionResult<SubscriptionPlanDto>> CreatePlan([FromBody] AdminPlanRequest request)
    {
        var plan = new SubscriptionPlan
        {
            Name = request.Name, Description = request.Description,
            Tier = Enum.Parse<SubscriptionTier>(request.Tier),
            TargetRole = request.TargetRole,
            MonthlyPriceEgp = request.MonthlyPriceEgp, YearlyPriceEgp = request.YearlyPriceEgp,
            MonthlyPriceUsd = request.MonthlyPriceUsd, YearlyPriceUsd = request.YearlyPriceUsd,
            MaxAiMessagesPerDay = request.MaxAiMessagesPerDay,
            AllowPhotoUpload = request.AllowPhotoUpload,
            AllowPriorityListing = request.AllowPriorityListing,
            AllowAdvancedAnalytics = request.AllowAdvancedAnalytics,
            MaxVehicles = request.MaxVehicles, MaxActiveBookings = request.MaxActiveBookings,
            AllowDataExport = request.AllowDataExport, AllowFeaturedBadge = request.AllowFeaturedBadge,
            AppleMonthlyProductId = request.AppleMonthlyProductId, AppleYearlyProductId = request.AppleYearlyProductId,
            GoogleMonthlyProductId = request.GoogleMonthlyProductId, GoogleYearlyProductId = request.GoogleYearlyProductId,
            IsActive = true
        };

        _context.SubscriptionPlans.Add(plan);
        await _context.SaveChangesAsync();

        return Created($"/api/admin/plans/{plan.Id}", ToPlanDto(plan));
    }

    [HttpPut("plans/{id}")]
    public async Task<IActionResult> UpdatePlan(Guid id, [FromBody] AdminPlanRequest request)
    {
        var plan = await _context.SubscriptionPlans.FindAsync(id)
            ?? throw new KeyNotFoundException("Plan not found.");

        plan.Name = request.Name;
        plan.Description = request.Description;
        plan.Tier = Enum.Parse<SubscriptionTier>(request.Tier);
        plan.TargetRole = request.TargetRole;
        plan.MonthlyPriceEgp = request.MonthlyPriceEgp;
        plan.YearlyPriceEgp = request.YearlyPriceEgp;
        plan.MonthlyPriceUsd = request.MonthlyPriceUsd;
        plan.YearlyPriceUsd = request.YearlyPriceUsd;
        plan.MaxAiMessagesPerDay = request.MaxAiMessagesPerDay;
        plan.AllowPhotoUpload = request.AllowPhotoUpload;
        plan.AllowPriorityListing = request.AllowPriorityListing;
        plan.AllowAdvancedAnalytics = request.AllowAdvancedAnalytics;
        plan.MaxVehicles = request.MaxVehicles;
        plan.MaxActiveBookings = request.MaxActiveBookings;
        plan.AllowDataExport = request.AllowDataExport;
        plan.AllowFeaturedBadge = request.AllowFeaturedBadge;
        plan.AppleMonthlyProductId = request.AppleMonthlyProductId;
        plan.AppleYearlyProductId = request.AppleYearlyProductId;
        plan.GoogleMonthlyProductId = request.GoogleMonthlyProductId;
        plan.GoogleYearlyProductId = request.GoogleYearlyProductId;

        await _context.SaveChangesAsync();
        return Ok(new { message = "Plan updated." });
    }

    [HttpDelete("plans/{id}")]
    public async Task<IActionResult> DeactivatePlan(Guid id)
    {
        var plan = await _context.SubscriptionPlans.FindAsync(id)
            ?? throw new KeyNotFoundException("Plan not found.");

        plan.IsActive = false;
        await _context.SaveChangesAsync();
        return Ok(new { message = "Plan deactivated." });
    }
}
