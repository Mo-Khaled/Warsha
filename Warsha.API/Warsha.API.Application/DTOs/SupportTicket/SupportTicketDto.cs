namespace Warsha.API.Application.DTOs.SupportTicket;

public class SupportTicketDto
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string UserName { get; set; } = string.Empty;
    public string UserEmail { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty;
    public string Subject { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public string? AdminResponse { get; set; }
    public DateTime? ResolvedAt { get; set; }
    public bool? CustomerConfirmedSolved { get; set; }
    public int? SatisfactionRating { get; set; }
    public string? CustomerFeedback { get; set; }
    public DateTime? CustomerFeedbackAt { get; set; }
    public DateTime? ReopenedAt { get; set; }
    public DateTime CreatedAt { get; set; }
}
