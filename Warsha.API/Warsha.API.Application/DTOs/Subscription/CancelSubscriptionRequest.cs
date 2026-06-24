using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Subscription;

public class CancelSubscriptionRequest
{
    [StringLength(1000)]
    public string? Reason { get; set; }
}
