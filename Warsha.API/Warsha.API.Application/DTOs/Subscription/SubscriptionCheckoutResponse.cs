namespace Warsha.API.Application.DTOs.Subscription;

public class SubscriptionCheckoutResponse
{
    public string PaymentUrl { get; set; } = string.Empty;
    public Guid TransactionId { get; set; }
    public string Gateway { get; set; } = string.Empty;
}
