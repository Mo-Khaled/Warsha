using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class PaymentMethod : BaseEntity
{
    public Guid UserId { get; set; }
    public PaymentGateway Gateway { get; set; }
    public string GatewayCustomerId { get; set; } = string.Empty;
    public string? GatewayPaymentMethodId { get; set; }
    public string? CardLast4 { get; set; }
    public string? CardBrand { get; set; }
    public bool IsDefault { get; set; }
    public DateTime? ExpiresAt { get; set; }

    public User User { get; set; } = null!;
}
