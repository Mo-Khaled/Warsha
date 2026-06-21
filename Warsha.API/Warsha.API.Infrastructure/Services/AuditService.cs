using Microsoft.AspNetCore.Http;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Infrastructure.Services;

public interface IAuditService
{
    Task LogAsync(string action, string entityType, Guid? entityId = null, string? details = null);
}

public class AuditService : IAuditService
{
    private readonly WarshaDbContext _context;
    private readonly IHttpContextAccessor _httpContextAccessor;

    public AuditService(WarshaDbContext context, IHttpContextAccessor httpContextAccessor)
    {
        _context = context;
        _httpContextAccessor = httpContextAccessor;
    }

    public async Task LogAsync(string action, string entityType, Guid? entityId = null, string? details = null)
    {
        var userIdClaim = _httpContextAccessor.HttpContext?.User.FindFirst("user_id")?.Value;
        Guid? userId = userIdClaim != null ? Guid.Parse(userIdClaim) : null;

        _context.AuditLogs.Add(new AuditLog
        {
            UserId = userId,
            Action = action,
            EntityType = entityType,
            EntityId = entityId,
            NewValues = details,
            IpAddress = _httpContextAccessor.HttpContext?.Connection.RemoteIpAddress?.ToString()
        });

        await _context.SaveChangesAsync();
    }
}
