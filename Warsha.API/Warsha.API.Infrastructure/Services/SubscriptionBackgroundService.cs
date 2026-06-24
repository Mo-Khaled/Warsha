using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class SubscriptionBackgroundService : BackgroundService
{
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<SubscriptionBackgroundService> _logger;
    private readonly TimeSpan _interval;

    public SubscriptionBackgroundService(
        IServiceScopeFactory scopeFactory,
        ILogger<SubscriptionBackgroundService> logger,
        IConfiguration config)
    {
        _scopeFactory = scopeFactory;
        _logger = logger;
        var minutes = config.GetValue("Subscription:RenewalCheckIntervalMinutes", 60);
        _interval = TimeSpan.FromMinutes(minutes);
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                using var scope = _scopeFactory.CreateScope();
                var subscriptionService = scope.ServiceProvider.GetRequiredService<ISubscriptionService>();
                await subscriptionService.HandleExpiredSubscriptionsAsync();
                _logger.LogInformation("Subscription expiration check completed");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during subscription background processing");
            }

            await Task.Delay(_interval, stoppingToken);
        }
    }
}
