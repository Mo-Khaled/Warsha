using Microsoft.EntityFrameworkCore;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Data.Seed;

namespace Warsha.API.Tests;

public class AdminBootstrapperTests
{
    [Fact]
    public async Task EnsureAdminExistsAsync_UpdatesExistingAdminPasswordFromEnvironment()
    {
        const string email = "admin@warsha.app";
        const string oldPassword = "OldPassword@123";
        const string newPassword = "NewPassword@123";

        using var context = CreateContext();
        var adminRole = new Role { Name = "ADMIN" };
        context.Roles.Add(adminRole);
        context.Users.Add(new User
        {
            Email = email,
            EmailVerified = true,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(oldPassword),
            Provider = AuthProvider.EMAIL,
            FullName = "System Admin",
            Role = adminRole,
            IsActive = true
        });
        await context.SaveChangesAsync();

        using var adminEnvironment = AdminEnvironment.Override($" {email.ToUpperInvariant()} ", newPassword);

        await AdminBootstrapper.EnsureAdminExistsAsync(context, isDevelopment: false);

        var updatedAdmin = await context.Users.SingleAsync();
        Assert.Equal(email, updatedAdmin.Email);
        Assert.True(updatedAdmin.EmailVerified);
        Assert.True(updatedAdmin.IsActive);
        Assert.Equal(adminRole.Id, updatedAdmin.RoleId);
        Assert.True(BCrypt.Net.BCrypt.Verify(newPassword, updatedAdmin.PasswordHash));
    }

    private static WarshaDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<WarshaDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options;

        return new WarshaDbContext(options);
    }

    private sealed class AdminEnvironment : IDisposable
    {
        private readonly string? _originalEmail = Environment.GetEnvironmentVariable("ADMIN_EMAIL");
        private readonly string? _originalPassword = Environment.GetEnvironmentVariable("ADMIN_PASSWORD");

        private AdminEnvironment(string email, string password)
        {
            Environment.SetEnvironmentVariable("ADMIN_EMAIL", email);
            Environment.SetEnvironmentVariable("ADMIN_PASSWORD", password);
        }

        public static AdminEnvironment Override(string email, string password) => new(email, password);

        public void Dispose()
        {
            Environment.SetEnvironmentVariable("ADMIN_EMAIL", _originalEmail);
            Environment.SetEnvironmentVariable("ADMIN_PASSWORD", _originalPassword);
        }
    }
}
