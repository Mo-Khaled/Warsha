using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Exceptions;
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
                var body = JsonSerializer.Serialize(new
                {
                    code = ApiErrorCodes.AccountDisabled,
                    message = "Account is disabled."
                });
                await context.Response.WriteAsync(body);
                return;
            }

            dbContext.SetCurrentUser(userId);

            await dbContext.Database.ExecuteSqlInterpolatedAsync(
                $"SET LOCAL app.current_user_id = '{userId}'");
        }

        await _next(context);
    }
}
