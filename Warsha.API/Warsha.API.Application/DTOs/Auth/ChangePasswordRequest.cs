using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Auth;

public class ChangePasswordRequest
{
    [Required, StringLength(128)]
    public string CurrentPassword { get; set; } = string.Empty;

    [Required, StringLength(128, MinimumLength = 8)]
    [RegularExpression(@"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&#]).{8,}$",
        ErrorMessage = "Password must contain at least one uppercase, one lowercase, one digit, and one special character.")]
    public string NewPassword { get; set; } = string.Empty;
}
