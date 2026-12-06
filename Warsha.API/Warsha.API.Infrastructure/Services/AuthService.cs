using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Npgsql;
using Warsha.API.Application.Common;
using Warsha.API.Application.DTOs.Auth;
using Warsha.API.Application.DTOs.User;
using Warsha.API.Application.Exceptions;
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
    private readonly IGoogleTokenValidator? _googleTokenValidator;

    public AuthService(
        WarshaDbContext context,
        IJwtService jwtService,
        IEmailService emailService,
        IConfiguration configuration,
        IGoogleTokenValidator? googleTokenValidator = null)
    {
        _context = context;
        _jwtService = jwtService;
        _emailService = emailService;
        _configuration = configuration;
        _googleTokenValidator = googleTokenValidator;
    }

    public async Task<RegisterResponse> RegisterAsync(RegisterRequest request)
    {
        if (request.Role is not ("CUSTOMER" or "WORKSHOP_OWNER"))
            throw new InvalidOperationException("Role must be CUSTOMER or WORKSHOP_OWNER.");

        var email = NormalizeEmail(request.Email);
        var normalizedPhone = NormalizePhone(request.Phone);

        var role = await _context.Roles.FirstOrDefaultAsync(r => r.Name == request.Role)
            ?? throw new InvalidOperationException("Invalid role.");

        var existingUser = await _context.Users.FirstOrDefaultAsync(u => u.Email == email);
        if (existingUser != null)
        {
            if (existingUser.EmailVerified)
                throw new ApiException(
                    StatusCodes.Status409Conflict,
                    ApiErrorCodes.EmailAlreadyExists,
                    "This email address is already associated with an existing account.");

            await EnsurePhoneIsAvailableAsync(normalizedPhone, existingUser.Id);

            existingUser.FullName = NameFormatter.CapitalizeWords(request.FullName);
            existingUser.NameAr = string.IsNullOrWhiteSpace(request.NameAr)
                ? null
                : request.NameAr.Trim();
            existingUser.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password);
            existingUser.Phone = normalizedPhone;
            existingUser.RoleId = role.Id;
            existingUser.IsActive = true;

            await GenerateAndSendOtpAsync(existingUser);

            return new RegisterResponse
            {
                Message = "A new verification code has been sent to your email.",
                Email = existingUser.Email,
                RequiresVerification = true
            };
        }

        await EnsurePhoneIsAvailableAsync(normalizedPhone);

        var user = new User
        {
            Email = email,
            EmailVerified = false,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password),
            Provider = AuthProvider.EMAIL,
            FullName = NameFormatter.CapitalizeWords(request.FullName),
            NameAr = string.IsNullOrWhiteSpace(request.NameAr) ? null : request.NameAr.Trim(),
            Phone = normalizedPhone,
            RoleId = role.Id,
            IsActive = true
        };

        _context.Users.Add(user);
        await SaveChangesHandlingPhoneConflictAsync();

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
        var email = NormalizeEmail(request.Email);
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Email == email)
            ?? throw new InvalidOperationException("User not found.");

        if (user.EmailVerified)
            throw new InvalidOperationException("Email is already verified.");

        var validOtp = await ValidateOtpAsync(user, request.Code);
        validOtp.IsUsed = true;
        user.EmailVerified = true;
        await _context.SaveChangesAsync();

        return await IssueAuthResponseAsync(user);
    }

    public async Task ResendOtpAsync(ResendOtpRequest request)
    {
        var email = NormalizeEmail(request.Email);
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Email == email)
            ?? throw new InvalidOperationException("User not found.");

        if (user.EmailVerified)
            throw new InvalidOperationException("Email is already verified.");

        await GenerateAndSendOtpAsync(user);
    }

    public async Task<AuthResponse> LoginAsync(LoginRequest request)
    {
        var email = NormalizeEmail(request.Email);
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Email == email)
            ?? throw new InvalidOperationException("Invalid email or password.");

        if (!user.IsActive)
            throw new ApiException(403, ApiErrorCodes.AccountDisabled, "Account is disabled.");

        if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
            throw new InvalidOperationException("Invalid email or password.");

        if (!user.EmailVerified)
        {
            await GenerateAndSendOtpAsync(user);
            throw new InvalidOperationException("Email not verified. A new verification code has been sent.");
        }

        if (user.Role.Name == "ADMIN")
        {
            await GenerateAndSendOtpAsync(user);
            return new AuthResponse { RequiresOtp = true };
        }

        return await IssueAuthResponseAsync(user);
    }

    public async Task<AuthResponse> GoogleLoginAsync(GoogleLoginRequest request)
    {
        if (_googleTokenValidator is not { IsConfigured: true })
            throw new ApiException(
                StatusCodes.Status503ServiceUnavailable,
                ApiErrorCodes.GoogleSignInUnavailable,
                "Google sign-in is not available right now.");

        var roleName = string.IsNullOrWhiteSpace(request.Role) ? "CUSTOMER" : request.Role.Trim().ToUpperInvariant();
        if (roleName is not ("CUSTOMER" or "WORKSHOP_OWNER"))
            throw new InvalidOperationException("Role must be CUSTOMER or WORKSHOP_OWNER.");

        var identity = await _googleTokenValidator.ValidateAsync(request.IdToken);
        // An unverified Google email could belong to someone else: never link or create on it.
        if (identity == null || !identity.EmailVerified || string.IsNullOrWhiteSpace(identity.Email))
            throw new ApiException(
                StatusCodes.Status401Unauthorized,
                ApiErrorCodes.InvalidGoogleToken,
                "Google sign-in failed. Please try again.");

        var email = NormalizeEmail(identity.Email);
        var user = await _context.Users.Include(u => u.Role).FirstOrDefaultAsync(u => u.GoogleId == identity.Subject)
            ?? await _context.Users.Include(u => u.Role).FirstOrDefaultAsync(u => u.Email == email);

        if (user == null)
        {
            var role = await _context.Roles.FirstOrDefaultAsync(r => r.Name == roleName)
                ?? throw new InvalidOperationException("Invalid role.");
            var name = string.IsNullOrWhiteSpace(identity.Name) ? email.Split('@')[0] : identity.Name.Trim();

            user = new User
            {
                Email = email,
                EmailVerified = true,
                // No password yet: an unguessable hash. "Forgot password" can set one later.
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(Convert.ToBase64String(RandomNumberGenerator.GetBytes(32))),
                Provider = AuthProvider.GOOGLE,
                GoogleId = identity.Subject,
                FullName = NameFormatter.CapitalizeWords(name),
                Role = role,
                RoleId = role.Id,
                IsActive = true
            };
            _context.Users.Add(user);
        }
        else
        {
            if (!user.IsActive)
                throw new ApiException(403, ApiErrorCodes.AccountDisabled, "Account is disabled.");

            // Admins keep email + password with the emailed code.
            if (user.Role.Name == "ADMIN")
                throw new ApiException(
                    StatusCodes.Status403Forbidden,
                    ApiErrorCodes.GoogleSignInNotForAdmins,
                    "Admins sign in with email and password.");

            user.GoogleId ??= identity.Subject;
            // Google has verified this address, which also completes a pending email sign-up.
            user.EmailVerified = true;
        }

        await _context.SaveChangesAsync();
        return await IssueAuthResponseAsync(user);
    }

    public async Task<AuthResponse> VerifyLoginOtpAsync(VerifyOtpRequest request)
    {
        var email = NormalizeEmail(request.Email);
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Email == email)
            ?? throw new InvalidOperationException("Invalid or expired verification code.");

        if (!user.IsActive)
            throw new ApiException(403, ApiErrorCodes.AccountDisabled, "Account is disabled.");

        // This step only completes an already-verified account's login (e.g. admin 2FA).
        // Without this check, the OTP that LoginAsync sends to an unverified account
        // (to prompt them to verify) could be redeemed here to sign in while EmailVerified stays false.
        if (!user.EmailVerified)
            throw new InvalidOperationException("Invalid or expired verification code.");

        var validOtp = await ValidateOtpAsync(user, request.Code);
        validOtp.IsUsed = true;
        await _context.SaveChangesAsync();

        return await IssueAuthResponseAsync(user);
    }

    public async Task<TokenResponse> RefreshTokenAsync(RefreshTokenRequest request)
    {
        var tokenHash = HashToken(request.RefreshToken);
        var session = await _context.UserSessions.IgnoreQueryFilters()
            .Include(s => s.User)
            .ThenInclude(u => u.Role)
            .FirstOrDefaultAsync(s => s.RefreshToken == tokenHash && !s.IsRevoked)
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
            RefreshToken = HashToken(newRefreshToken),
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
        var tokenHash = HashToken(refreshToken);
        var session = await _context.UserSessions.IgnoreQueryFilters()
            .FirstOrDefaultAsync(s => s.UserId == userId && s.RefreshToken == tokenHash && !s.IsRevoked);

        if (session != null)
        {
            session.IsRevoked = true;
            await _context.SaveChangesAsync();
        }
    }

    public async Task LogoutAllDevicesAsync(Guid userId)
    {
        var sessions = await _context.UserSessions.IgnoreQueryFilters()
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

        if (BCrypt.Net.BCrypt.Verify(request.NewPassword, user.PasswordHash))
            throw new InvalidOperationException("New password must be different from your current password.");

        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.NewPassword);

        var activeSessions = await _context.UserSessions.IgnoreQueryFilters()
            .Where(s => s.UserId == userId && !s.IsRevoked)
            .ToListAsync();

        foreach (var session in activeSessions)
            session.IsRevoked = true;

        await _context.SaveChangesAsync();
    }

    public async Task ForgotPasswordAsync(ForgotPasswordRequest request)
    {
        var email = NormalizeEmail(request.Email);
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Email == email);
        if (user == null || !user.IsActive)
            return;

        await GenerateAndSendOtpAsync(user);
    }

    public async Task ResetPasswordAsync(ResetPasswordRequest request)
    {
        var email = NormalizeEmail(request.Email);
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Email == email)
            ?? throw new InvalidOperationException("Invalid or expired verification code.");

        if (!user.IsActive)
            throw new InvalidOperationException("Account is disabled.");

        var validOtp = await ValidateOtpAsync(user, request.Code);
        validOtp.IsUsed = true;
        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.NewPassword);
        user.EmailVerified = true;

        var activeSessions = await _context.UserSessions.IgnoreQueryFilters()
            .Where(s => s.UserId == user.Id && !s.IsRevoked)
            .ToListAsync();

        foreach (var session in activeSessions)
            session.IsRevoked = true;

        await _context.SaveChangesAsync();
    }

    private async Task<AuthResponse> IssueAuthResponseAsync(User user)
    {
        var accessToken = _jwtService.GenerateAccessToken(user, user.Role.Name);
        var refreshToken = _jwtService.GenerateRefreshToken();

        var session = new UserSession
        {
            UserId = user.Id,
            RefreshToken = HashToken(refreshToken),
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

    private async Task GenerateAndSendOtpAsync(User user)
    {
        var previousOtps = await _context.EmailOtps.IgnoreQueryFilters()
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
        await SaveChangesHandlingPhoneConflictAsync();

        await _emailService.SendOtpAsync(user.Email, code);
    }

    private async Task<EmailOtp> ValidateOtpAsync(User user, string code)
    {
        var latestOtp = await _context.EmailOtps.IgnoreQueryFilters()
            .Where(o => o.UserId == user.Id && !o.IsUsed)
            .OrderByDescending(o => o.CreatedAt)
            .FirstOrDefaultAsync();

        if (latestOtp == null || latestOtp.ExpiresAt <= DateTime.UtcNow)
            throw new InvalidOperationException("Invalid or expired verification code.");

        if (latestOtp.FailedAttempts >= 5)
            throw new InvalidOperationException("Too many failed attempts. Please request a new code.");

        if (latestOtp.CodeHash != HashOtp(code))
        {
            latestOtp.FailedAttempts++;
            await _context.SaveChangesAsync();
            throw new InvalidOperationException("Invalid or expired verification code.");
        }

        return latestOtp;
    }

    private async Task EnsurePhoneIsAvailableAsync(string? normalizedPhone, Guid? currentUserId = null)
    {
        if (string.IsNullOrWhiteSpace(normalizedPhone))
            return;

        // Only verified accounts truly own their phone number.
        // Unverified registrations are incomplete and must not block others.
        var phoneExists = await _context.Users.AnyAsync(u =>
            u.Phone == normalizedPhone &&
            (currentUserId == null || u.Id != currentUserId.Value) &&
            u.EmailVerified);

        if (!phoneExists)
            return;

        throw PhoneAlreadyExistsException();
    }

    private async Task SaveChangesHandlingPhoneConflictAsync()
    {
        try
        {
            await _context.SaveChangesAsync();
        }
        catch (DbUpdateException exception) when (IsPhoneUniqueViolation(exception))
        {
            throw PhoneAlreadyExistsException();
        }
    }

    private static bool IsPhoneUniqueViolation(DbUpdateException exception)
    {
        return exception.InnerException is PostgresException postgresException
            && postgresException.SqlState == PostgresErrorCodes.UniqueViolation
            && postgresException.ConstraintName?.Contains("Phone", StringComparison.OrdinalIgnoreCase) == true;
    }

    private static ApiException PhoneAlreadyExistsException() => new(
        StatusCodes.Status409Conflict,
        ApiErrorCodes.PhoneAlreadyExists,
        "This phone number is already associated with an existing account.");

    private static string? NormalizePhone(string? phone)
    {
        return string.IsNullOrWhiteSpace(phone) ? null : phone.Trim();
    }

    private static string NormalizeEmail(string email)
    {
        return email.Trim().ToLowerInvariant();
    }

    private static string HashToken(string token)
    {
        var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(token));
        return Convert.ToHexString(bytes).ToLowerInvariant();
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
        NameAr = user.NameAr,
        Phone = user.Phone,
        ProfileImage = user.ProfileImage,
        Role = roleName,
        EmailVerified = user.EmailVerified,
        IsActive = user.IsActive,
        CreatedAt = user.CreatedAt
    };
}
