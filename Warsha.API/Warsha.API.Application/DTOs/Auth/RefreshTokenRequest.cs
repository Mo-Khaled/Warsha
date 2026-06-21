using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Auth;

public class RefreshTokenRequest
{
    [Required]
    public string RefreshToken { get; set; } = string.Empty;
}
