namespace Warsha.API.Application.DTOs.Subscription;

public class SubscriptionPlanDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string Tier { get; set; } = string.Empty;
    public string TargetRole { get; set; } = string.Empty;
    public decimal MonthlyPriceEgp { get; set; }
    public decimal YearlyPriceEgp { get; set; }
    public decimal MonthlyPriceUsd { get; set; }
    public decimal YearlyPriceUsd { get; set; }
    public List<string> Features { get; set; } = new();

    // Store product identifiers the client queries for live, store-localized
    // pricing at purchase time — the price fields above are a fallback
    // display value only, not the source of truth for what's charged.
    public string? AppleMonthlyProductId { get; set; }
    public string? AppleYearlyProductId { get; set; }
    public string? GoogleMonthlyProductId { get; set; }
    public string? GoogleYearlyProductId { get; set; }
}
