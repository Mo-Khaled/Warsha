namespace Warsha.API.Application.DTOs.Payment;

public class AddPaymentMethodResponse
{
    public string SetupUrl { get; set; } = string.Empty;
    public string SessionId { get; set; } = string.Empty;
}
