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
        var features = new List<string>();
        if (plan.MaxAiMessagesPerDay == int.MaxValue) features.Add("Unlimited AI Chat");
        else features.Add($"{plan.MaxAiMessagesPerDay} AI messages/day");
        if (plan.AllowPhotoUpload) features.Add("Photo Uploads");
        if (plan.MaxVehicles == int.MaxValue) features.Add("Unlimited Vehicles");
        else features.Add($"Up to {plan.MaxVehicles} vehicle(s)");
        if (plan.AllowPriorityListing) features.Add("Priority Search Listing");
        if (plan.AllowAdvancedAnalytics) features.Add("Advanced Analytics");
        if (plan.MaxActiveBookings == int.MaxValue) features.Add("Unlimited Active Bookings");
        else features.Add($"Up to {plan.MaxActiveBookings} active bookings");
        if (plan.AllowDataExport) features.Add("Data Export (CSV/PDF)");
        if (plan.AllowFeaturedBadge) features.Add("Featured Badge");
        return features;
    }
}
