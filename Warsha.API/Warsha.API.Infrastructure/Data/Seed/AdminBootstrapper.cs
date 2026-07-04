using Microsoft.EntityFrameworkCore;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Data.Seed;

// Creates the one real admin account from environment variables at startup.
// Never seeds a hardcoded password - required in non-Development environments,
// skipped (with no fallback secret) if unset locally.
public static class AdminBootstrapper
{
    public static async Task EnsureAdminExistsAsync(WarshaDbContext context, bool isDevelopment)
    {
        var email = NormalizeEmail(Environment.GetEnvironmentVariable("ADMIN_EMAIL"));
        var password = Environment.GetEnvironmentVariable("ADMIN_PASSWORD");

        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
        {
            if (isDevelopment) return;
            throw new InvalidOperationException(
                "ADMIN_EMAIL and ADMIN_PASSWORD must be set to bootstrap the admin account.");
        }

        var adminRoleId = await context.Roles
            .Where(r => r.Name == "ADMIN")
            .Select(r => r.Id)
            .FirstAsync();

        var admin = await context.Users
            .FirstOrDefaultAsync(u => u.Email.ToLower() == email);

        if (admin == null)
        {
            context.Users.Add(new User
            {
                Email = email,
                EmailVerified = true,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(password),
                Provider = AuthProvider.EMAIL,
                FullName = "System Admin",
                RoleId = adminRoleId,
                IsActive = true
            });

            await context.SaveChangesAsync();
            return;
        }

        admin.Email = email;
        admin.EmailVerified = true;
        admin.Provider = AuthProvider.EMAIL;
        admin.RoleId = adminRoleId;
        admin.IsActive = true;

        if (!BCrypt.Net.BCrypt.Verify(password, admin.PasswordHash))
            admin.PasswordHash = BCrypt.Net.BCrypt.HashPassword(password);

        await context.SaveChangesAsync();
    }

    private static string? NormalizeEmail(string? email) =>
        string.IsNullOrWhiteSpace(email) ? null : email.Trim().ToLowerInvariant();
}
