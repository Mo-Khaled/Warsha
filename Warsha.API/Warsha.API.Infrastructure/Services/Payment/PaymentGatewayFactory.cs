using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Services.Payment;

public class PaymentGatewayFactory
{
    private readonly IEnumerable<IPaymentGatewayService> _gateways;

    public PaymentGatewayFactory(IEnumerable<IPaymentGatewayService> gateways)
    {
        _gateways = gateways;
    }

    public IPaymentGatewayService GetGateway(PaymentGateway gateway)
    {
        return _gateways.FirstOrDefault(g => g.Gateway == gateway)
            ?? throw new InvalidOperationException($"Payment gateway '{gateway}' is not configured.");
    }
}
