using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.SupportTicket;

public class CreateSupportTicketRequest
{
    [Required]
    public string Category { get; set; } = string.Empty;

    [Required, StringLength(200, MinimumLength = 1)]
    public string Subject { get; set; } = string.Empty;

    [Required, StringLength(2000, MinimumLength = 1)]
    public string Message { get; set; } = string.Empty;
}
