using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Services.Iap;

public class IapVerificationServiceFactory
{
    private readonly IEnumerable<IIapVerificationService> _services;

    public IapVerificationServiceFactory(IEnumerable<IIapVerificationService> services)
    {
        _services = services;
    }

    public IIapVerificationService GetService(PaymentGateway platform)
    {
        return _services.FirstOrDefault(s => s.Platform == platform)
            ?? throw new InvalidOperationException($"IAP platform '{platform}' is not configured.");
    }
}
