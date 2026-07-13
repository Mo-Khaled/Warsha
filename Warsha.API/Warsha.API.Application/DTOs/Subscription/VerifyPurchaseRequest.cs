using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Subscription;

// Deliberately does NOT accept a client-declared plan/product id — trusting
// the client about what was purchased would let it claim entitlement to a
// plan it didn't actually pay for. The verified purchase token is the only
// input; the backend independently asks Apple/Google which product it
// actually corresponds to and grants entitlement based on that, not on
// anything the client asserts. Reused for both the immediate post-purchase
// verification and for re-verifying each restored purchase on app open.
public class VerifyPurchaseRequest
{
    [Required, RegularExpression("APPLE|GOOGLE", ErrorMessage = "Platform must be APPLE or GOOGLE.")]
    public string Platform { get; set; } = string.Empty;

    [Required]
    public string PurchaseToken { get; set; } = string.Empty;
}
