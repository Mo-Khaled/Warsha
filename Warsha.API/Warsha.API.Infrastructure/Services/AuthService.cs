using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Warsha.API.Application.DTOs.Auth;
using Warsha.API.Application.DTOs.User;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Infrastructure.Services;

public class AuthService : IAuthService
{
    private readonly WarshaDbContext _context;
    private readonly IJwtService _jwtService;
    private readonly IEmailService _emailService;
    private readonly IConfiguration _configuration;

    public AuthService(WarshaDbContext context, IJwtService jwtService, IEmailService emailService, IConfiguration configuration)
    {
        _context = context;
        _jwtService = jwtService;
        _emailService = emailService;
        _configuration = configuration;
    }

    public async Task<RegisterResponse> RegisterAsync(RegisterRequest request)
    {
        if (await _context.Users.AnyAsync(u => u.Email == request.Email))
            throw new InvalidOperationException("Email already registered.");

        if (request.Role is not ("CUSTOMER" or "WORKSHOP_OWNER"))
            throw new InvalidOperationException("Role must be CUSTOMER or WORKSHOP_OWNER.");

        var role = await _context.Roles.FirstOrDefaultAsync(r => r.Name == request.Role)
            ?? throw new InvalidOperationException("Invalid role.");

        var user = new User
        {
            Email = request.Email,
            EmailVerified = false,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password),
            Provider = AuthProvider.EMAIL,
            FullName = request.FullName,
            RoleId = role.Id,
            IsActive = true
        };

        _context.Users.Add(user);
        await _context.SaveChangesAsync();

        await GenerateAndSendOtpAsync(user);

        return new RegisterResponse
        {
            Message = "Registration successful. Please verify your email with the OTP code sent to your inbox.",
            Email = user.Email,
            RequiresVerification = true
        };
    }

    public async Task<AuthResponse> VerifyOtpAsync(VerifyOtpRequest request)
    {
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Email == request.Email)
            ?? throw new InvalidOperationException("User not found.");

        if (user.EmailVerified)
            throw new InvalidOperationException("Email is already verified.");

        var otps = await _context.EmailOtps
            .Where(o => o.UserId == user.Id && !o.IsUsed)
            .OrderByDescending(o => o.CreatedAt)
            .ToListAsync();

        var codeHash = HashOtp(request.Code);

        var validOtp = otps.FirstOrDefault(o =>
            o.CodeHash == codeHash && o.ExpiresAt > DateTime.UtcNow);

        if (validOtp == null)
            throw new InvalidOperationException("Invalid or expired verification code.");

        validOtp.IsUsed = true;
        user.EmailVerified = true;
        await _context.SaveChangesAsync();

        var accessToken = _jwtService.GenerateAccessToken(user, user.Role.Name);
        var refreshToken = _jwtService.GenerateRefreshToken();

        var session = new UserSession
        {
            UserId = user.Id,
            RefreshToken = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddDays(int.Parse(_configuration["Jwt:RefreshTokenExpirationDays"] ?? "30")),
            IsRevoked = false
        };

        _context.UserSessions.Add(session);
        await _context.SaveChangesAsync();

        return new AuthResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            User = MapToDto(user, user.Role.Name)
        };
    }

    public async Task ResendOtpAsync(ResendOtpRequest request)
    {
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Email == request.Email)
            ?? throw new InvalidOperationException("User not found.");

        if (user.EmailVerified)
            throw new InvalidOperationException("Email is already verified.");

        await GenerateAndSendOtpAsync(user);
    }

    public async Task<AuthResponse> LoginAsync(LoginRequest request)
    {
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Email == request.Email)
            ?? throw new InvalidOperationException("Invalid email or password.");

        if (!user.IsActive)
            throw new InvalidOperationException("Account is disabled.");

        if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
            throw new InvalidOperationException("Invalid email or password.");

        if (!user.EmailVerified)
            throw new InvalidOperationException("Email not verified. Please verify your email before logging in.");

        var accessToken = _jwtService.GenerateAccessToken(user, user.Role.Name);
        var refreshToken = _jwtService.GenerateRefreshToken();

        var session = new UserSession
        {
            UserId = user.Id,
            RefreshToken = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddDays(int.Parse(_configuration["Jwt:RefreshTokenExpirationDays"] ?? "30")),
            IsRevoked = false
        };

        _context.UserSessions.Add(session);
        await _context.SaveChangesAsync();

        return new AuthResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            User = MapToDto(user, user.Role.Name)
        };
    }

    public async Task<TokenResponse> RefreshTokenAsync(RefreshTokenRequest request)
    {
        var session = await _context.UserSessions
            .Include(s => s.User)
            .ThenInclude(u => u.Role)
            .FirstOrDefaultAsync(s => s.RefreshToken == request.RefreshToken && !s.IsRevoked)
            ?? throw new InvalidOperationException("Invalid refresh token.");

        if (session.ExpiresAt < DateTime.UtcNow)
        {
            session.IsRevoked = true;
            await _context.SaveChangesAsync();
            throw new InvalidOperationException("Refresh token expired.");
        }

        session.IsRevoked = true;

        var newRefreshToken = _jwtService.GenerateRefreshToken();
        var newSession = new UserSession
        {
            UserId = session.UserId,
            RefreshToken = newRefreshToken,
            ExpiresAt = DateTime.UtcNow.AddDays(int.Parse(_configuration["Jwt:RefreshTokenExpirationDays"] ?? "30")),
            IsRevoked = false
        };

        _context.UserSessions.Add(newSession);
        await _context.SaveChangesAsync();

        var accessToken = _jwtService.GenerateAccessToken(session.User, session.User.Role.Name);

        return new TokenResponse
        {
            AccessToken = accessToken,
            RefreshToken = newRefreshToken
        };
    }

    public async Task LogoutAsync(Guid userId, string refreshToken)
    {
        var session = await _context.UserSessions
            .FirstOrDefaultAsync(s => s.UserId == userId && s.RefreshToken == refreshToken && !s.IsRevoked);

        if (session != null)
        {
            session.IsRevoked = true;
            await _context.SaveChangesAsync();
        }
    }

    public async Task LogoutAllDevicesAsync(Guid userId)
    {
        var sessions = await _context.UserSessions
            .Where(s => s.UserId == userId && !s.IsRevoked)
            .ToListAsync();

        foreach (var session in sessions)
            session.IsRevoked = true;

        await _context.SaveChangesAsync();
    }

    public async Task ChangePasswordAsync(Guid userId, ChangePasswordRequest request)
    {
        var user = await _context.Users.FindAsync(userId)
            ?? throw new InvalidOperationException("User not found.");

        if (!BCrypt.Net.BCrypt.Verify(request.CurrentPassword, user.PasswordHash))
            throw new InvalidOperationException("Current password is incorrect.");

        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.NewPassword);
        await _context.SaveChangesAsync();
    }

    private async Task GenerateAndSendOtpAsync(User user)
    {
        var previousOtps = await _context.EmailOtps
            .Where(o => o.UserId == user.Id && !o.IsUsed)
            .ToListAsync();

        foreach (var otp in previousOtps)
            otp.IsUsed = true;

        var code = Random.Shared.Next(100000, 999999).ToString();

        var emailOtp = new EmailOtp
        {
            UserId = user.Id,
            CodeHash = HashOtp(code),
            ExpiresAt = DateTime.UtcNow.AddMinutes(5),
            IsUsed = false
        };

        _context.EmailOtps.Add(emailOtp);
        await _context.SaveChangesAsync();

        await _emailService.SendOtpAsync(user.Email, code);
    }

    private static string HashOtp(string code)
    {
        var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(code));
        return Convert.ToHexString(bytes).ToLowerInvariant();
    }

    private static UserDto MapToDto(User user, string roleName) => new()
    {
        Id = user.Id,
        Email = user.Email,
        FullName = user.FullName,
        Phone = user.Phone,
        ProfileImage = user.ProfileImage,
        Role = roleName,
        EmailVerified = user.EmailVerified,
        IsActive = user.IsActive,
        CreatedAt = user.CreatedAt
    };
}
