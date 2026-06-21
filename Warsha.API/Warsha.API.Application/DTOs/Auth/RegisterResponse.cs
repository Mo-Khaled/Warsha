namespace Warsha.API.Application.DTOs.Auth;

public class RegisterResponse
{
    public string Message { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public bool RequiresVerification { get; set; }
}
