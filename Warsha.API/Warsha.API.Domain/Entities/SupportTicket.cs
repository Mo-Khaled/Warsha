using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class SupportTicket : BaseEntity
{
    public Guid UserId { get; set; }
    public SupportTicketCategory Category { get; set; }
    public string Subject { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public SupportTicketStatus Status { get; set; } = SupportTicketStatus.OPEN;
    public string? AdminResponse { get; set; }
    public Guid? ResolvedByAdminId { get; set; }
    public DateTime? ResolvedAt { get; set; }
    public bool? CustomerConfirmedSolved { get; set; }
    public int? SatisfactionRating { get; set; }
    public string? CustomerFeedback { get; set; }
    public DateTime? CustomerFeedbackAt { get; set; }
    public DateTime? ReopenedAt { get; set; }

    public User User { get; set; } = null!;

    /// <summary>Clears prior customer feedback so a re-resolved ticket can collect fresh feedback.</summary>
    public void ResetCustomerFeedback()
    {
        CustomerConfirmedSolved = null;
        SatisfactionRating = null;
        CustomerFeedback = null;
        CustomerFeedbackAt = null;
        ReopenedAt = null;
    }
}
