using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

public class CurrentUserService : ICurrentUserService
{
    private readonly IHttpContextAccessor _httpContextAccessor;

    public CurrentUserService(IHttpContextAccessor httpContextAccessor)
    {
        _httpContextAccessor = httpContextAccessor;
    }

    public Guid UserId => Guid.Parse(
        _httpContextAccessor.HttpContext?.User.FindFirst("user_id")?.Value
        ?? throw new UnauthorizedAccessException("User not authenticated."));

    public string Role =>
        _httpContextAccessor.HttpContext?.User.FindFirst(ClaimTypes.Role)?.Value
        ?? throw new UnauthorizedAccessException("User not authenticated.");

    public string Email =>
        _httpContextAccessor.HttpContext?.User.FindFirst(ClaimTypes.Email)?.Value
        ?? throw new UnauthorizedAccessException("User not authenticated.");
}
