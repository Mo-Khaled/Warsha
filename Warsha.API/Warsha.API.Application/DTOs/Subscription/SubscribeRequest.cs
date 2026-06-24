using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Subscription;

public class SubscribeRequest
{
    [Required]
    public Guid PlanId { get; set; }

    [Required, RegularExpression("MONTHLY|YEARLY", ErrorMessage = "BillingCycle must be MONTHLY or YEARLY.")]
    public string BillingCycle { get; set; } = string.Empty;

    [Required, RegularExpression("STRIPE|PAYMOB|FAWRY", ErrorMessage = "Gateway must be STRIPE, PAYMOB, or FAWRY.")]
    public string Gateway { get; set; } = string.Empty;

    public string? ReturnUrl { get; set; }
}
