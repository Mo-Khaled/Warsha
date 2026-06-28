using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Auth;

public class ForgotPasswordRequest
{
    [Required, EmailAddress, StringLength(256)]
    public string Email { get; set; } = string.Empty;
}
