using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Subscription;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services.Iap;

namespace Warsha.API.Infrastructure.Services;

public class SubscriptionService : ISubscriptionService
{
    private readonly WarshaDbContext _context;
    private readonly ICacheService _cache;
    private readonly IapVerificationServiceFactory _iapFactory;

    public SubscriptionService(WarshaDbContext context, ICacheService cache, IapVerificationServiceFactory iapFactory)
    {
        _context = context;
        _cache = cache;
        _iapFactory = iapFactory;
    }

    public async Task<List<SubscriptionPlanDto>> GetAvailablePlansAsync(string? role)
    {
        var query = _context.SubscriptionPlans.Where(p => p.IsActive);
        if (!string.IsNullOrWhiteSpace(role))
            query = query.Where(p => p.TargetRole == role.ToUpper());

        var plans = await query.OrderBy(p => p.Tier).ToListAsync();
        return plans.Select(SubscriptionMappings.ToPlanDto).ToList();
    }

    public async Task<UserSubscriptionDto?> GetActiveSubscriptionAsync(Guid userId)
    {
        var sub = await _context.UserSubscriptions
            .IgnoreQueryFilters()
            .Include(s => s.Plan)
            .FirstOrDefaultAsync(s => s.UserId == userId
                && s.Status == SubscriptionStatus.ACTIVE
                && s.EndDate > DateTime.UtcNow);

        return sub is null ? null : SubscriptionMappings.ToSubscriptionDto(sub);
    }

    // Reused for both the immediate post-purchase verification and for
    // re-verifying each purchase the client's restorePurchases() surfaces —
    // verifying a token is identical work either way, so one endpoint/method
    // covers both flows.
    public async Task<UserSubscriptionDto> VerifyPurchaseAsync(Guid userId, VerifyPurchaseRequest request)
    {
        var platform = Enum.Parse<PaymentGateway>(request.Platform);
        var iapService = _iapFactory.GetService(platform);

        var verification = await iapService.VerifyAsync(request.PurchaseToken);
        if (!verification.Success)
            throw new InvalidOperationException(verification.FailureReason ?? "Purchase could not be verified.");

        var user = await _context.Users.Include(u => u.Role).FirstOrDefaultAsync(u => u.Id == userId)
            ?? throw new KeyNotFoundException("User not found.");

        var candidatePlans = await _context.SubscriptionPlans
            .Where(p => p.TargetRole == user.Role.Name && p.IsActive)
            .ToListAsync();

        var match = FindPlanByProductId(candidatePlans, platform, verification.VerifiedProductId)
            ?? throw new InvalidOperationException($"Verified product '{verification.VerifiedProductId}' does not match any plan for this account.");

        // Idempotent: calling this again for a purchase already recorded
        // (e.g. a restore replaying an already-verified transaction) just
        // returns the current state instead of duplicating the transaction.
        var alreadyRecorded = await _context.PaymentTransactions
            .AnyAsync(t => t.Gateway == platform && t.GatewayTransactionId == verification.TransactionId);

        var subscription = await _context.UserSubscriptions
            .IgnoreQueryFilters()
            .Include(s => s.Plan)
            .FirstOrDefaultAsync(s => s.UserId == userId && s.Gateway == platform && s.GatewaySubscriptionId == verification.TransactionId);

        if (subscription is null)
        {
            subscription = new UserSubscription { UserId = userId };
            _context.UserSubscriptions.Add(subscription);
        }

        subscription.PlanId = match.Plan.Id;
        subscription.BillingCycle = match.Cycle;
        subscription.Status = SubscriptionStatus.ACTIVE;
        subscription.StartDate = subscription.StartDate == default ? DateTime.UtcNow : subscription.StartDate;
        subscription.EndDate = verification.ExpiresAt;
        subscription.CancelledAt = null;
        subscription.AutoRenew = true;
        subscription.Gateway = platform;
        subscription.GatewaySubscriptionId = verification.TransactionId;

        if (!alreadyRecorded)
        {
            var amount = match.Cycle == BillingCycle.MONTHLY
                ? match.Plan.MonthlyPriceEgp
                : match.Plan.YearlyPriceEgp;

            _context.PaymentTransactions.Add(new PaymentTransaction
            {
                UserSubscriptionId = subscription.Id,
                UserId = userId,
                Gateway = platform,
                GatewayTransactionId = verification.TransactionId,
                AmountEgp = amount,
                Currency = "EGP",
                Status = PaymentStatus.COMPLETED,
                PaidAt = DateTime.UtcNow
            });
        }

        await _context.SaveChangesAsync();
        await _cache.RemoveAsync($"subscription:features:{userId}");

        subscription.Plan = match.Plan;
        return SubscriptionMappings.ToSubscriptionDto(subscription);
    }

    public async Task HandleExpiredSubscriptionsAsync()
    {
        var expired = await _context.UserSubscriptions
            .IgnoreQueryFilters()
            .Where(s => s.Status == SubscriptionStatus.ACTIVE && s.EndDate <= DateTime.UtcNow)
            .ToListAsync();

        foreach (var sub in expired)
        {
            sub.Status = SubscriptionStatus.EXPIRED;
            await _cache.RemoveAsync($"subscription:features:{sub.UserId}");
        }

        await _context.SaveChangesAsync();
    }

    private static (SubscriptionPlan Plan, BillingCycle Cycle)? FindPlanByProductId(
        List<SubscriptionPlan> plans, PaymentGateway platform, string productId)
    {
        foreach (var plan in plans)
        {
            if (platform == PaymentGateway.APPLE)
            {
                if (plan.AppleMonthlyProductId == productId) return (plan, BillingCycle.MONTHLY);
                if (plan.AppleYearlyProductId == productId) return (plan, BillingCycle.YEARLY);
            }
            else
            {
                if (plan.GoogleMonthlyProductId == productId) return (plan, BillingCycle.MONTHLY);
                if (plan.GoogleYearlyProductId == productId) return (plan, BillingCycle.YEARLY);
            }
        }

        return null;
    }
}
