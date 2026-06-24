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
}
