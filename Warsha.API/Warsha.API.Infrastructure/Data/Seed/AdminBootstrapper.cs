using Microsoft.EntityFrameworkCore;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Data.Seed;

// Creates admin accounts from environment variables at startup.
// ADMIN_EMAIL accepts a single email or comma-separated list.
// All accounts share ADMIN_PASSWORD.
// Never seeds a hardcoded password - required in non-Development environments,
// skipped (with no fallback secret) if unset locally.
public static class AdminBootstrapper
{
    public static async Task EnsureAdminExistsAsync(WarshaDbContext context, bool isDevelopment)
    {
        var emailsRaw = Environment.GetEnvironmentVariable("ADMIN_EMAIL");
        var password = Environment.GetEnvironmentVariable("ADMIN_PASSWORD");

        if (string.IsNullOrWhiteSpace(emailsRaw) || string.IsNullOrWhiteSpace(password))
        {
            if (isDevelopment) return;
            throw new InvalidOperationException(
                "ADMIN_EMAIL and ADMIN_PASSWORD must be set to bootstrap the admin account.");
        }

        var email2 = Environment.GetEnvironmentVariable("ADMIN_EMAIL2");

        var emails = emailsRaw
            .Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Concat(string.IsNullOrWhiteSpace(email2) ? [] : [email2])
            .Select(e => e.Trim().ToLowerInvariant())
            .Where(e => !string.IsNullOrWhiteSpace(e))
            .Distinct()
            .ToList();

        var adminRoleId = await context.Roles
            .Where(r => r.Name == "ADMIN")
            .Select(r => r.Id)
            .FirstAsync();

        foreach (var email in emails)
        {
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
            }
            else
            {
                admin.Email = email;
                admin.EmailVerified = true;
                admin.Provider = AuthProvider.EMAIL;
                admin.RoleId = adminRoleId;
                admin.IsActive = true;

                if (!BCrypt.Net.BCrypt.Verify(password, admin.PasswordHash))
                    admin.PasswordHash = BCrypt.Net.BCrypt.HashPassword(password);
            }
        }

        await context.SaveChangesAsync();
    }
}
