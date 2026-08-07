using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Auth;

public class RegisterRequest
{
    [Required, StringLength(100, MinimumLength = 2)]
    public string FullName { get; set; } = string.Empty;

    [StringLength(100, MinimumLength = 2)]
    public string? NameAr { get; set; }

    [Required, EmailAddress, StringLength(256)]
    public string Email { get; set; } = string.Empty;

    [Required, StringLength(128, MinimumLength = 8)]
    [RegularExpression(@"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&#]).{8,}$",
        ErrorMessage = "Password must contain at least one uppercase, one lowercase, one digit, and one special character.")]
    public string Password { get; set; } = string.Empty;

    [Phone, StringLength(30)]
    public string? Phone { get; set; }

    [Required, RegularExpression("CUSTOMER|WORKSHOP_OWNER", ErrorMessage = "Role must be CUSTOMER or WORKSHOP_OWNER.")]
    public string Role { get; set; } = string.Empty;
}
