using Warsha.API.Domain.Enums;

namespace Warsha.API.Application.Interfaces;

public interface IPaymentGatewayService
{
    PaymentGateway Gateway { get; }
    Task<PaymentInitiationResult> InitiatePaymentAsync(PaymentRequest request);
    Task<PaymentVerificationResult> VerifyPaymentAsync(string transactionId);
    Task<bool> ValidateWebhookSignatureAsync(string payload, string signature);
    Task<WebhookEvent> ParseWebhookAsync(string payload);
    Task CancelRecurringPaymentAsync(string gatewaySubscriptionId);

    // Starts a "save a card for later" flow, independent of any charge.
    // Only meaningfully supported by card-based gateways (Stripe); gateways
    // without a saved-card concept (Paymob, Fawry) should throw
    // NotSupportedException.
    Task<PaymentInitiationResult> InitiateSetupAsync(Guid userId, string? existingGatewayCustomerId, string? returnUrl);
}

public class PaymentRequest
{
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "EGP";
    public string ReturnUrl { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public Dictionary<string, string> Metadata { get; set; } = new();
}

public class PaymentInitiationResult
{
    public string RedirectUrl { get; set; } = string.Empty;
    public string GatewayOrderId { get; set; } = string.Empty;
    public string GatewayTransactionId { get; set; } = string.Empty;
}

public class PaymentVerificationResult
{
    public bool Success { get; set; }
    public string GatewayTransactionId { get; set; } = string.Empty;
    public decimal Amount { get; set; }
}

public class WebhookEvent
{
    public string Type { get; set; } = string.Empty;
    public string GatewayTransactionId { get; set; } = string.Empty;
    public string? GatewaySubscriptionId { get; set; }
    public decimal? Amount { get; set; }
    public string? Currency { get; set; }
    public Dictionary<string, string> Metadata { get; set; } = new();

    // Populated only for a "payment_method_added" event (a save-card setup
    // session completing) — everything a PaymentMethod row needs.
    public string? CardLast4 { get; set; }
    public string? CardBrand { get; set; }
    public DateTime? CardExpiresAt { get; set; }
    public string? GatewayCustomerId { get; set; }
    public string? GatewayPaymentMethodId { get; set; }
}
