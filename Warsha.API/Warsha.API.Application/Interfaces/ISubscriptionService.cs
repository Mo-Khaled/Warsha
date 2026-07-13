using Warsha.API.Application.DTOs.Subscription;

namespace Warsha.API.Application.Interfaces;

public interface ISubscriptionService
{
    Task<List<SubscriptionPlanDto>> GetAvailablePlansAsync(string? role);
    Task<UserSubscriptionDto?> GetActiveSubscriptionAsync(Guid userId);
    Task<UserSubscriptionDto> VerifyPurchaseAsync(Guid userId, VerifyPurchaseRequest request);
    Task HandleExpiredSubscriptionsAsync();
}
