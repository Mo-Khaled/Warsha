using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class PaymentTransaction : BaseEntity
{
    public Guid UserSubscriptionId { get; set; }
    public Guid UserId { get; set; }
    public PaymentGateway Gateway { get; set; }
    public string GatewayTransactionId { get; set; } = string.Empty;
    public string? GatewayOrderId { get; set; }
    public decimal AmountEgp { get; set; }
    public decimal? AmountUsd { get; set; }
    public string Currency { get; set; } = "EGP";
    public PaymentStatus Status { get; set; }
    public DateTime? PaidAt { get; set; }
    public string? FailureReason { get; set; }
    public string? WebhookPayload { get; set; }

    public User User { get; set; } = null!;
    public UserSubscription Subscription { get; set; } = null!;
}
