using Warsha.API.Application.DTOs.User;

namespace Warsha.API.Application.DTOs.Auth;

public class AuthResponse
{
    public bool RequiresOtp { get; set; }
    public string AccessToken { get; set; } = string.Empty;
    public string RefreshToken { get; set; } = string.Empty;
    public UserDto? User { get; set; }
}
