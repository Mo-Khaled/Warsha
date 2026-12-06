using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Warsha.API.Application.DTOs.Auth;
using Warsha.API.Application.Exceptions;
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

    [Fact]
    public async Task GoogleLoginAsync_CreatesVerifiedCustomerForNewGoogleAccount()
    {
        using var context = CreateContext();
        context.Roles.AddRange(new Role { Name = "CUSTOMER" }, new Role { Name = "WORKSHOP_OWNER" });
        await context.SaveChangesAsync();
        var service = CreateService(context, new FakeGoogleTokenValidator(new GoogleIdentity("g-1", "New.User@Gmail.com", true, "new user", null)));

        var response = await service.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "token" });

        Assert.Equal("new.user@gmail.com", response.User?.Email);
        Assert.Equal("CUSTOMER", response.User?.Role);
        Assert.True(response.User?.EmailVerified);
        var user = await context.Users.SingleAsync();
        Assert.Equal("g-1", user.GoogleId);
        Assert.Equal(AuthProvider.GOOGLE, user.Provider);
        Assert.Equal("New User", user.FullName);
    }

    [Fact]
    public async Task GoogleLoginAsync_UsesRequestedOwnerRoleForNewAccount()
    {
        using var context = CreateContext();
        context.Roles.AddRange(new Role { Name = "CUSTOMER" }, new Role { Name = "WORKSHOP_OWNER" });
        await context.SaveChangesAsync();
        var service = CreateService(context, new FakeGoogleTokenValidator(new GoogleIdentity("g-2", "owner@gmail.com", true, "Owner", null)));

        var response = await service.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "token", Role = "WORKSHOP_OWNER" });

        Assert.Equal("WORKSHOP_OWNER", response.User?.Role);
    }

    [Fact]
    public async Task GoogleLoginAsync_LinksExistingEmailAccountAndKeepsItsRole()
    {
        using var context = CreateContext();
        var owner = new Role { Name = "WORKSHOP_OWNER" };
        context.Roles.AddRange(new Role { Name = "CUSTOMER" }, owner);
        context.Users.Add(NewUser("owner@example.com", owner, emailVerified: false));
        await context.SaveChangesAsync();
        var service = CreateService(context, new FakeGoogleTokenValidator(new GoogleIdentity("g-3", "owner@example.com", true, "Owner", null)));

        var response = await service.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "token", Role = "CUSTOMER" });

        Assert.Equal("WORKSHOP_OWNER", response.User?.Role);
        var user = await context.Users.SingleAsync();
        Assert.Equal("g-3", user.GoogleId);
        Assert.True(user.EmailVerified);
    }

    [Fact]
    public async Task GoogleLoginAsync_RejectsUnverifiedGoogleEmail()
    {
        using var context = CreateContext();
        var customer = new Role { Name = "CUSTOMER" };
        context.Roles.Add(customer);
        context.Users.Add(NewUser("victim@example.com", customer));
        await context.SaveChangesAsync();
        var service = CreateService(context, new FakeGoogleTokenValidator(new GoogleIdentity("g-4", "victim@example.com", false, "X", null)));

        var error = await Assert.ThrowsAsync<ApiException>(() => service.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "token" }));

        Assert.Equal(ApiErrorCodes.InvalidGoogleToken, error.Code);
        Assert.Null((await context.Users.SingleAsync()).GoogleId);
    }

    [Fact]
    public async Task GoogleLoginAsync_RejectsInvalidToken()
    {
        using var context = CreateContext();
        context.Roles.Add(new Role { Name = "CUSTOMER" });
        await context.SaveChangesAsync();
        var service = CreateService(context, new FakeGoogleTokenValidator(null));

        var error = await Assert.ThrowsAsync<ApiException>(() => service.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "bad" }));

        Assert.Equal(ApiErrorCodes.InvalidGoogleToken, error.Code);
        Assert.Empty(context.Users);
    }

    [Fact]
    public async Task GoogleLoginAsync_RefusesAdminsAndDisabledAccounts()
    {
        using var context = CreateContext();
        var admin = new Role { Name = "ADMIN" };
        var customer = new Role { Name = "CUSTOMER" };
        context.Roles.AddRange(admin, customer);
        context.Users.Add(NewUser("admin@example.com", admin));
        var disabled = NewUser("off@example.com", customer);
        disabled.IsActive = false;
        context.Users.Add(disabled);
        await context.SaveChangesAsync();

        var asAdmin = CreateService(context, new FakeGoogleTokenValidator(new GoogleIdentity("g-5", "admin@example.com", true, "A", null)));
        var adminError = await Assert.ThrowsAsync<ApiException>(() => asAdmin.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "t" }));
        Assert.Equal(ApiErrorCodes.GoogleSignInNotForAdmins, adminError.Code);

        var asDisabled = CreateService(context, new FakeGoogleTokenValidator(new GoogleIdentity("g-6", "off@example.com", true, "O", null)));
        var disabledError = await Assert.ThrowsAsync<ApiException>(() => asDisabled.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "t" }));
        Assert.Equal(ApiErrorCodes.AccountDisabled, disabledError.Code);
    }

    [Fact]
    public async Task GoogleLoginAsync_IsUnavailableWithoutConfiguration()
    {
        using var context = CreateContext();
        var service = CreateService(context, new FakeGoogleTokenValidator(null, configured: false));

        var error = await Assert.ThrowsAsync<ApiException>(() => service.GoogleLoginAsync(new GoogleLoginRequest { IdToken = "t" }));

        Assert.Equal(ApiErrorCodes.GoogleSignInUnavailable, error.Code);
    }

    private static AuthService CreateService(WarshaDbContext context, IGoogleTokenValidator google) =>
        new(context, new FakeJwtService(), new FakeEmailService(), new ConfigurationBuilder().Build(), google);

    private static User NewUser(string email, Role role, bool emailVerified = true) => new()
    {
        Email = email,
        EmailVerified = emailVerified,
        PasswordHash = BCrypt.Net.BCrypt.HashPassword("Password@123"),
        Provider = AuthProvider.EMAIL,
        FullName = "Existing User",
        Role = role,
        IsActive = true
    };

    private sealed class FakeGoogleTokenValidator(GoogleIdentity? identity, bool configured = true) : IGoogleTokenValidator
    {
        public bool IsConfigured => configured;
        public Task<GoogleIdentity?> ValidateAsync(string idToken) => Task.FromResult(identity);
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
