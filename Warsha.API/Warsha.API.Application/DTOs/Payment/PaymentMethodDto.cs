namespace Warsha.API.Application.DTOs.Payment;

public class PaymentMethodDto
{
    public Guid Id { get; set; }
    public string Gateway { get; set; } = string.Empty;
    public string? CardLast4 { get; set; }
    public string? CardBrand { get; set; }
    public bool IsDefault { get; set; }
}
