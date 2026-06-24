namespace Warsha.API.Application.DTOs.Admin;

public class AdminSubscriptionStatsDto
{
    public int TotalSubscribers { get; set; }
    public int ActiveSubscriptions { get; set; }
    public decimal MonthlyRevenueEgp { get; set; }
    public decimal MonthlyRevenueUsd { get; set; }
    public Dictionary<string, int> SubscriptionsByGateway { get; set; } = new();
    public Dictionary<string, int> SubscriptionsByPlan { get; set; } = new();
    public int CancelledThisMonth { get; set; }
}
