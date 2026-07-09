using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.SupportTicket;

public class ResolveSupportTicketRequest
{
    [Required]
    public string Status { get; set; } = string.Empty;

    [StringLength(2000)]
    public string? AdminResponse { get; set; }
}
