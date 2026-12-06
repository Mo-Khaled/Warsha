using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Auth;

public class GoogleLoginRequest
{
    /// <summary>The ID token Google Sign-In returned to the app.</summary>
    [Required, StringLength(4096)]
    public string IdToken { get; set; } = string.Empty;

    /// <summary>
    /// Role for a new account: CUSTOMER (default) or WORKSHOP_OWNER. Ignored
    /// when the Google account already belongs to a user.
    /// </summary>
    [StringLength(32)]
    public string? Role { get; set; }
}
