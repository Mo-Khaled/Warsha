using Warsha.API.Domain.Enums;

namespace Warsha.API.Application.Interfaces;

public interface IIapVerificationService
{
    PaymentGateway Platform { get; }

    // Verifies a purchase token/receipt directly with the store (Apple/Google)
    // rather than trusting anything the client claims about the purchase.
    // The verified product id comes back in the result — it's what the store
    // says was actually purchased, used to look up which plan/cycle to grant.
    Task<IapVerificationResult> VerifyAsync(string purchaseToken);
}

public class IapVerificationResult
{
    public bool Success { get; set; }
    public string TransactionId { get; set; } = string.Empty;
    public string VerifiedProductId { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public string? FailureReason { get; set; }
}
