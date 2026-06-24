using Warsha.API.Application.DTOs.Subscription;

namespace Warsha.API.Application.Interfaces;

public interface IFeatureGateService
{
    Task<bool> CanUseAiChatAsync(Guid userId);
    Task<int> GetRemainingAiMessagesAsync(Guid userId);
    Task<bool> CanUploadPhotosAsync(Guid userId);
    Task<bool> HasPriorityListingAsync(Guid userId);
    Task<bool> HasAdvancedAnalyticsAsync(Guid userId);
    Task<bool> CanAddVehicleAsync(Guid userId);
    Task<bool> CanAcceptBookingAsync(Guid userId);
    Task<bool> CanExportDataAsync(Guid userId);
    Task<bool> HasFeaturedBadgeAsync(Guid userId);
    Task<FeatureAccessDto> GetAllFeaturesAsync(Guid userId);
}
