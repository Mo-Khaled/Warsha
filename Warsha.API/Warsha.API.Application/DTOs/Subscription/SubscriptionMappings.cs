using Warsha.API.Domain.Entities;

namespace Warsha.API.Application.DTOs.Subscription;

public static class SubscriptionMappings
{
    public static SubscriptionPlanDto ToPlanDto(SubscriptionPlan plan)
    {
        return new SubscriptionPlanDto
        {
            Id = plan.Id,
            Name = plan.Name,
            Description = plan.Description,
            Tier = plan.Tier.ToString(),
            TargetRole = plan.TargetRole,
            MonthlyPriceEgp = plan.MonthlyPriceEgp,
            YearlyPriceEgp = plan.YearlyPriceEgp,
            MonthlyPriceUsd = plan.MonthlyPriceUsd,
            YearlyPriceUsd = plan.YearlyPriceUsd,
            Features = BuildFeatureList(plan),
            AppleMonthlyProductId = plan.AppleMonthlyProductId,
            AppleYearlyProductId = plan.AppleYearlyProductId,
            GoogleMonthlyProductId = plan.GoogleMonthlyProductId,
            GoogleYearlyProductId = plan.GoogleYearlyProductId
        };
    }

    public static UserSubscriptionDto ToSubscriptionDto(UserSubscription sub)
    {
        return new UserSubscriptionDto
        {
            Id = sub.Id,
            PlanName = sub.Plan.Name,
            Tier = sub.Plan.Tier.ToString(),
            BillingCycle = sub.BillingCycle.ToString(),
            Status = sub.Status.ToString(),
            StartDate = sub.StartDate,
            EndDate = sub.EndDate,
            AutoRenew = sub.AutoRenew,
            Gateway = sub.Gateway?.ToString(),
            CreatedAt = sub.CreatedAt
        };
    }

    private static List<string> BuildFeatureList(SubscriptionPlan plan)
    {
        var isCustomer = plan.TargetRole == "CUSTOMER";
        var features = new List<string>();

        if (plan.MaxAiMessagesPerDay == int.MaxValue) features.Add("Unlimited AI Chat");
        else features.Add($"{plan.MaxAiMessagesPerDay} AI messages/day");

        if (plan.AllowPhotoUpload) features.Add("Photo Uploads");

        // Vehicles are a customer-only concept (their garage); active bookings
        // are a workshop-owner-only concept (jobs they can accept at once) —
        // showing both regardless of TargetRole confused customers with
        // workshop-facing limits and vice versa.
        if (isCustomer)
        {
            if (plan.MaxVehicles == int.MaxValue) features.Add("Unlimited Vehicles");
            else features.Add($"Up to {plan.MaxVehicles} vehicle(s)");
        }
        else
        {
            if (plan.MaxActiveBookings == int.MaxValue) features.Add("Unlimited Active Bookings");
            else features.Add($"Up to {plan.MaxActiveBookings} active bookings");
            if (plan.AllowPriorityListing) features.Add("Priority Search Listing");
            if (plan.AllowAdvancedAnalytics) features.Add("Advanced Analytics");
            if (plan.AllowFeaturedBadge) features.Add("Featured Badge");
        }

        if (plan.AllowDataExport)
        {
            features.Add(isCustomer ? "Vehicle History Export (CSV/PDF)" : "Business Data Export (CSV/PDF)");
        }

        return features;
    }
}
