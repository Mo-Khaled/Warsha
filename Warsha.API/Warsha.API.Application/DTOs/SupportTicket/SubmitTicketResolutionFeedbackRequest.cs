using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.SupportTicket;

public class SubmitTicketResolutionFeedbackRequest
{
    /// <summary>True closes a solved ticket; false reopens it for follow-up.</summary>
    public bool IsSolved { get; set; }

    [Range(1, 5)]
    public int? Rating { get; set; }

    [StringLength(1000)]
    public string? Comment { get; set; }
}
