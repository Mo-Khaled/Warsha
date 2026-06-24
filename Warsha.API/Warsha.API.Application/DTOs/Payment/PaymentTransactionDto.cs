namespace Warsha.API.Application.DTOs.Payment;

public class PaymentTransactionDto
{
    public Guid Id { get; set; }
    public string Gateway { get; set; } = string.Empty;
    public string GatewayTransactionId { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public DateTime? PaidAt { get; set; }
    public DateTime CreatedAt { get; set; }
}
