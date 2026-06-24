namespace Warsha.API.Application.DTOs.Subscription;

public class UserSubscriptionDto
{
    public Guid Id { get; set; }
    public string PlanName { get; set; } = string.Empty;
    public string Tier { get; set; } = string.Empty;
    public string BillingCycle { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public bool AutoRenew { get; set; }
    public string? Gateway { get; set; }
    public DateTime CreatedAt { get; set; }
}
