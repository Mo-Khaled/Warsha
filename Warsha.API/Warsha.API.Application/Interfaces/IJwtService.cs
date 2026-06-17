using Warsha.API.Domain.Entities;

namespace Warsha.API.Application.Interfaces;

public interface IJwtService
{
    string GenerateAccessToken(User user, string roleName);
    string GenerateRefreshToken();
}
