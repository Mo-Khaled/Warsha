using Warsha.API.Application.DTOs.Payment;
using Warsha.API.Application.DTOs.Subscription;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Application.Interfaces;

public interface ISubscriptionService
{
    Task<List<SubscriptionPlanDto>> GetAvailablePlansAsync(string? role);
    Task<UserSubscriptionDto?> GetActiveSubscriptionAsync(Guid userId);
    Task<SubscriptionCheckoutResponse> SubscribeAsync(Guid userId, SubscribeRequest request);
    Task CancelSubscriptionAsync(Guid userId, CancelSubscriptionRequest request);
    Task ProcessGatewayWebhookAsync(PaymentGateway gateway, string payload, string signature);
    Task HandleExpiredSubscriptionsAsync();
    Task<AddPaymentMethodResponse> CreatePaymentMethodSetupAsync(Guid userId, string? returnUrl);
}
