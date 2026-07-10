using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Workshop;

public class WorkshopPhoneNumberRequest
{
    [Required, StringLength(20, MinimumLength = 1)]
    public string Number { get; set; } = string.Empty;

    [Required]
    public string Type { get; set; } = string.Empty;
}
