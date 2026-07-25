using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Warsha.API.Application.DTOs.Auth;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.Tests;

public class AuthServiceTests
{
    [Fact]
    public async Task LoginAsync_MatchesEmailAfterTrimmingAndLowercasing()
    {
        const string password = "Password@123";

        using var context = CreateContext();
        var role = new Role { Name = "CUSTOMER" };
        context.Roles.Add(role);
        context.Users.Add(new User
        {
            Email = "user@example.com",
            EmailVerified = true,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(password),
            Provider = AuthProvider.EMAIL,
            FullName = "Test User",
            NameAr = "مستخدم تجريبي",
            Role = role,
            IsActive = true
        });
        await context.SaveChangesAsync();

        var service = new AuthService(
            context,
            new FakeJwtService(),
            new FakeEmailService(),
            new ConfigurationBuilder().Build());

        var response = await service.LoginAsync(new LoginRequest
        {
            Email = " USER@EXAMPLE.COM ",
            Password = password
        });

        Assert.False(response.RequiresOtp);
        Assert.Equal("user@example.com", response.User?.Email);
        Assert.Equal("مستخدم تجريبي", response.User?.NameAr);
        Assert.Equal("CUSTOMER", response.User?.Role);
    }

    private static WarshaDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<WarshaDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options;

        return new WarshaDbContext(options);
    }

    private sealed class FakeJwtService : IJwtService
    {
        public string GenerateAccessToken(User user, string roleName) => $"access-{user.Id}-{roleName}";

        public string GenerateRefreshToken() => "refresh-token";
    }

    private sealed class FakeEmailService : IEmailService
    {
        public Task SendOtpAsync(string toEmail, string otpCode) => Task.CompletedTask;
        public Task SendEmailAsync(string toEmail, string subject, string htmlBody) => Task.CompletedTask;
    }
}
