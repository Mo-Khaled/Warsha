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

    public ICollection<UserSubscription> Subscriptions { get; set; } = new List<UserSubscription>();
}
