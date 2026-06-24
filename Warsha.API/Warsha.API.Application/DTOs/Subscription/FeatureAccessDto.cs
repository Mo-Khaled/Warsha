namespace Warsha.API.Application.DTOs.Subscription;

public class FeatureAccessDto
{
    public string Tier { get; set; } = "FREE";
    public bool CanUseAiChat { get; set; }
    public int RemainingAiMessages { get; set; }
    public bool CanUploadPhotos { get; set; }
    public bool HasPriorityListing { get; set; }
    public bool HasAdvancedAnalytics { get; set; }
    public bool CanAddVehicle { get; set; }
    public int MaxVehicles { get; set; }
    public bool CanAcceptBooking { get; set; }
    public int MaxActiveBookings { get; set; }
    public bool CanExportData { get; set; }
    public bool HasFeaturedBadge { get; set; }
}
