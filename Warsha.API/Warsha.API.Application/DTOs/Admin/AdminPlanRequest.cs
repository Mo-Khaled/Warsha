using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Admin;

public class AdminPlanRequest
{
    [Required, StringLength(200, MinimumLength = 1)]
    public string Name { get; set; } = string.Empty;

    [StringLength(1000)]
    public string? Description { get; set; }

    [Required, RegularExpression("FREE|PREMIUM", ErrorMessage = "Tier must be FREE or PREMIUM.")]
    public string Tier { get; set; } = string.Empty;

    [Required, RegularExpression("CUSTOMER|WORKSHOP_OWNER", ErrorMessage = "TargetRole must be CUSTOMER or WORKSHOP_OWNER.")]
    public string TargetRole { get; set; } = string.Empty;

    [Range(0, double.MaxValue)]
    public decimal MonthlyPriceEgp { get; set; }

    [Range(0, double.MaxValue)]
    public decimal YearlyPriceEgp { get; set; }

    [Range(0, double.MaxValue)]
    public decimal MonthlyPriceUsd { get; set; }

    [Range(0, double.MaxValue)]
    public decimal YearlyPriceUsd { get; set; }

    [Range(0, int.MaxValue)]
    public int MaxAiMessagesPerDay { get; set; }

    public bool AllowPhotoUpload { get; set; }
    public bool AllowPriorityListing { get; set; }
    public bool AllowAdvancedAnalytics { get; set; }

    [Range(0, int.MaxValue)]
    public int MaxVehicles { get; set; }

    [Range(0, int.MaxValue)]
    public int MaxActiveBookings { get; set; }

    public bool AllowDataExport { get; set; }
    public bool AllowFeaturedBadge { get; set; }

    public string? AppleMonthlyProductId { get; set; }
    public string? AppleYearlyProductId { get; set; }
    public string? GoogleMonthlyProductId { get; set; }
    public string? GoogleYearlyProductId { get; set; }
}
