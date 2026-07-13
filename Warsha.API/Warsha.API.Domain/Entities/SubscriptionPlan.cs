using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class SubscriptionPlan : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public SubscriptionTier Tier { get; set; }
    public string TargetRole { get; set; } = string.Empty;
    public decimal MonthlyPriceEgp { get; set; }
    public decimal YearlyPriceEgp { get; set; }
    public decimal MonthlyPriceUsd { get; set; }
    public decimal YearlyPriceUsd { get; set; }
    public int MaxAiMessagesPerDay { get; set; }
    public bool AllowPhotoUpload { get; set; }
    public bool AllowPriorityListing { get; set; }
    public bool AllowAdvancedAnalytics { get; set; }
    public int MaxVehicles { get; set; }
    public int MaxActiveBookings { get; set; }
    public bool AllowDataExport { get; set; }
    public bool AllowFeaturedBadge { get; set; }
    public bool IsActive { get; set; } = true;

    // Store product identifiers this plan maps to. Each billing cycle needs
    // its own SKU (Apple requires a distinct product per subscription
    // duration; Google Play equivalently uses a distinct base plan). Null
    // until the matching product is created in App Store Connect / Play
    // Console — see the subscription setup docs for what to create.
    public string? AppleMonthlyProductId { get; set; }
    public string? AppleYearlyProductId { get; set; }
    public string? GoogleMonthlyProductId { get; set; }
    public string? GoogleYearlyProductId { get; set; }

    public ICollection<UserSubscription> Subscriptions { get; set; } = new List<UserSubscription>();
}
