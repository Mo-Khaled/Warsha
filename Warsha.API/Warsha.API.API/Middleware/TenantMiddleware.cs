using Microsoft.EntityFrameworkCore;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Middleware;

public class TenantMiddleware
{
    private readonly RequestDelegate _next;

    public TenantMiddleware(RequestDelegate next)
    {
        _next = next;
    }

    public async Task InvokeAsync(HttpContext context, WarshaDbContext dbContext)
    {
        var userIdClaim = context.User.FindFirst("user_id")?.Value;
        if (userIdClaim != null && Guid.TryParse(userIdClaim, out var userId))
        {
            var user = await dbContext.Users.FindAsync(userId);
            if (user == null || !user.IsActive)
            {
                context.Response.StatusCode = 401;
                context.Response.ContentType = "application/json";
                await context.Response.WriteAsync("{\"error\":\"Account is disabled.\"}");
                return;
            }

            dbContext.SetCurrentUser(userId);

            await dbContext.Database.ExecuteSqlRawAsync(
                string.Concat("SET LOCAL app.current_user_id = '", userId.ToString(), "'"));
        }

        await _next(context);
    }
}
