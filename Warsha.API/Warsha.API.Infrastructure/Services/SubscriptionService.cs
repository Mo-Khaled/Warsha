using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Payment;
using Warsha.API.Application.DTOs.Subscription;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services.Payment;

namespace Warsha.API.Infrastructure.Services;

public class SubscriptionService : ISubscriptionService
{
    private readonly WarshaDbContext _context;
    private readonly ICacheService _cache;
    private readonly PaymentGatewayFactory _gatewayFactory;

    public SubscriptionService(WarshaDbContext context, ICacheService cache, PaymentGatewayFactory gatewayFactory)
    {
        _context = context;
        _cache = cache;
        _gatewayFactory = gatewayFactory;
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

    public async Task<SubscriptionCheckoutResponse> SubscribeAsync(Guid userId, SubscribeRequest request)
    {
        var plan = await ValidateSubscriptionRequest(userId, request);

        var billingCycle = Enum.Parse<BillingCycle>(request.BillingCycle);
        var gateway = Enum.Parse<PaymentGateway>(request.Gateway);
        var amount = billingCycle == BillingCycle.MONTHLY ? plan.MonthlyPriceEgp : plan.YearlyPriceEgp;

        var subscription = await CreatePendingSubscription(userId, plan.Id, billingCycle, gateway);
        var transaction = await CreatePendingTransaction(subscription.Id, userId, gateway, amount);

        return await InitiateGatewayPayment(transaction, subscription, plan.Name, billingCycle, gateway, amount, request.ReturnUrl);
    }

    public async Task CancelSubscriptionAsync(Guid userId, CancelSubscriptionRequest request)
    {
        var subscription = await _context.UserSubscriptions
            .IgnoreQueryFilters()
            .FirstOrDefaultAsync(s => s.UserId == userId && s.Status == SubscriptionStatus.ACTIVE)
            ?? throw new KeyNotFoundException("No active subscription found.");

        subscription.AutoRenew = false;
        subscription.CancelledAt = DateTime.UtcNow;
        subscription.Status = SubscriptionStatus.CANCELLED;

        if (subscription.GatewaySubscriptionId is not null && subscription.Gateway is not null)
        {
            var gatewayService = _gatewayFactory.GetGateway(subscription.Gateway.Value);
            await gatewayService.CancelRecurringPaymentAsync(subscription.GatewaySubscriptionId);
        }

        await _context.SaveChangesAsync();
        await _cache.RemoveAsync($"subscription:features:{userId}");
    }

    public async Task<AddPaymentMethodResponse> CreatePaymentMethodSetupAsync(Guid userId, string? returnUrl)
    {
        var gatewayService = _gatewayFactory.GetGateway(PaymentGateway.STRIPE);

        var existingCustomerId = await _context.PaymentMethods
            .Where(m => m.UserId == userId && m.Gateway == PaymentGateway.STRIPE)
            .Select(m => m.GatewayCustomerId)
            .FirstOrDefaultAsync();

        var result = await gatewayService.InitiateSetupAsync(userId, existingCustomerId, returnUrl);

        return new AddPaymentMethodResponse
        {
            SetupUrl = result.RedirectUrl,
            SessionId = result.GatewayOrderId
        };
    }

    public async Task ProcessGatewayWebhookAsync(PaymentGateway gateway, string payload, string signature)
    {
        var gatewayService = _gatewayFactory.GetGateway(gateway);

        if (!await gatewayService.ValidateWebhookSignatureAsync(payload, signature))
            throw new InvalidOperationException("Invalid webhook signature.");

        var webhookEvent = await gatewayService.ParseWebhookAsync(payload);

        // A save-card setup session has no associated PaymentTransaction —
        // handle it separately before the transaction-centric lookup below,
        // which would otherwise silently no-op on a null transaction.
        if (webhookEvent.Type == "payment_method_added")
        {
            await HandlePaymentMethodAddedAsync(gateway, webhookEvent);
            return;
        }

        var transaction = await _context.PaymentTransactions
            .Include(t => t.Subscription)
            .FirstOrDefaultAsync(t => t.GatewayTransactionId == webhookEvent.GatewayTransactionId
                && t.Gateway == gateway);

        if (transaction is null) return;
        if (transaction.Status == PaymentStatus.COMPLETED) return;

        switch (webhookEvent.Type)
        {
            case "payment_success":
                HandlePaymentSuccess(transaction, webhookEvent, payload);
                break;
            case "payment_failed":
                HandlePaymentFailure(transaction, payload);
                break;
            case "subscription_cancelled":
                HandleSubscriptionCancelled(transaction);
                break;
        }

        await _context.SaveChangesAsync();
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

    private async Task<SubscriptionPlan> ValidateSubscriptionRequest(Guid userId, SubscribeRequest request)
    {
        var plan = await _context.SubscriptionPlans.FindAsync(request.PlanId)
            ?? throw new KeyNotFoundException("Subscription plan not found.");

        if (!plan.IsActive)
            throw new InvalidOperationException("This plan is no longer available.");

        if (plan.Tier == SubscriptionTier.FREE)
            throw new InvalidOperationException("Cannot subscribe to a free plan via payment.");

        var user = await _context.Users.Include(u => u.Role).FirstOrDefaultAsync(u => u.Id == userId)
            ?? throw new KeyNotFoundException("User not found.");

        if (plan.TargetRole != user.Role.Name)
            throw new InvalidOperationException($"This plan is for {plan.TargetRole} users only.");

        var hasActiveSub = await _context.UserSubscriptions
            .IgnoreQueryFilters()
            .AnyAsync(s => s.UserId == userId && s.Status == SubscriptionStatus.ACTIVE && s.EndDate > DateTime.UtcNow);

        if (hasActiveSub)
            throw new InvalidOperationException("You already have an active subscription.");

        return plan;
    }

    private async Task<UserSubscription> CreatePendingSubscription(Guid userId, Guid planId, BillingCycle billingCycle, PaymentGateway gateway)
    {
        var endDate = billingCycle == BillingCycle.MONTHLY
            ? DateTime.UtcNow.AddMonths(1)
            : DateTime.UtcNow.AddYears(1);

        var subscription = new UserSubscription
        {
            UserId = userId,
            PlanId = planId,
            BillingCycle = billingCycle,
            Status = SubscriptionStatus.PAST_DUE,
            StartDate = DateTime.UtcNow,
            EndDate = endDate,
            AutoRenew = true,
            Gateway = gateway
        };

        _context.UserSubscriptions.Add(subscription);
        await _context.SaveChangesAsync();
        return subscription;
    }

    private async Task<PaymentTransaction> CreatePendingTransaction(Guid subscriptionId, Guid userId, PaymentGateway gateway, decimal amount)
    {
        var transaction = new PaymentTransaction
        {
            UserSubscriptionId = subscriptionId,
            UserId = userId,
            Gateway = gateway,
            GatewayTransactionId = Guid.NewGuid().ToString(),
            AmountEgp = amount,
            Currency = "EGP",
            Status = PaymentStatus.PENDING
        };

        _context.PaymentTransactions.Add(transaction);
        await _context.SaveChangesAsync();
        return transaction;
    }

    private async Task<SubscriptionCheckoutResponse> InitiateGatewayPayment(
        PaymentTransaction transaction, UserSubscription subscription,
        string planName, BillingCycle billingCycle, PaymentGateway gateway, decimal amount, string? returnUrl)
    {
        var gatewayService = _gatewayFactory.GetGateway(gateway);
        var paymentResult = await gatewayService.InitiatePaymentAsync(new PaymentRequest
        {
            Amount = amount,
            Currency = "EGP",
            ReturnUrl = returnUrl ?? "",
            Description = $"{planName} - {billingCycle}",
            Metadata = new Dictionary<string, string>
            {
                ["subscription_id"] = subscription.Id.ToString(),
                ["transaction_id"] = transaction.Id.ToString(),
                ["user_id"] = subscription.UserId.ToString()
            }
        });

        transaction.GatewayTransactionId = paymentResult.GatewayTransactionId;
        transaction.GatewayOrderId = paymentResult.GatewayOrderId;
        await _context.SaveChangesAsync();

        return new SubscriptionCheckoutResponse
        {
            PaymentUrl = paymentResult.RedirectUrl,
            TransactionId = transaction.Id,
            Gateway = gateway.ToString()
        };
    }

    private void HandlePaymentSuccess(PaymentTransaction transaction, WebhookEvent webhookEvent, string payload)
    {
        if (transaction.Status != PaymentStatus.PENDING) return;
        if (webhookEvent.Amount.HasValue && webhookEvent.Amount.Value != transaction.AmountEgp)
            throw new InvalidOperationException($"Payment amount mismatch: expected {transaction.AmountEgp}, received {webhookEvent.Amount.Value}.");

        transaction.Status = PaymentStatus.COMPLETED;
        transaction.PaidAt = DateTime.UtcNow;
        transaction.Subscription.Status = SubscriptionStatus.ACTIVE;
        transaction.WebhookPayload = payload;
        _cache.RemoveAsync($"subscription:features:{transaction.UserId}");
    }

    private void HandlePaymentFailure(PaymentTransaction transaction, string payload)
    {
        if (transaction.Status != PaymentStatus.PENDING) return;
        transaction.Status = PaymentStatus.FAILED;
        transaction.FailureReason = "Payment failed at gateway";
        transaction.Subscription.Status = SubscriptionStatus.PAST_DUE;
        transaction.WebhookPayload = payload;
    }

    private void HandleSubscriptionCancelled(PaymentTransaction transaction)
    {
        transaction.Subscription.Status = SubscriptionStatus.CANCELLED;
        transaction.Subscription.CancelledAt = DateTime.UtcNow;
        _cache.RemoveAsync($"subscription:features:{transaction.UserId}");
    }

    private async Task HandlePaymentMethodAddedAsync(PaymentGateway gateway, WebhookEvent webhookEvent)
    {
        if (!webhookEvent.Metadata.TryGetValue("user_id", out var userIdRaw) || !Guid.TryParse(userIdRaw, out var userId))
            return;
        if (string.IsNullOrEmpty(webhookEvent.GatewayPaymentMethodId)) return;

        var alreadySaved = await _context.PaymentMethods.AnyAsync(m =>
            m.Gateway == gateway && m.GatewayPaymentMethodId == webhookEvent.GatewayPaymentMethodId);
        if (alreadySaved) return;

        var hasExistingMethod = await _context.PaymentMethods.AnyAsync(m => m.UserId == userId);

        _context.PaymentMethods.Add(new PaymentMethod
        {
            UserId = userId,
            Gateway = gateway,
            GatewayCustomerId = webhookEvent.GatewayCustomerId ?? string.Empty,
            GatewayPaymentMethodId = webhookEvent.GatewayPaymentMethodId,
            CardLast4 = webhookEvent.CardLast4,
            CardBrand = webhookEvent.CardBrand,
            ExpiresAt = webhookEvent.CardExpiresAt,
            IsDefault = !hasExistingMethod
        });

        await _context.SaveChangesAsync();
    }
}
