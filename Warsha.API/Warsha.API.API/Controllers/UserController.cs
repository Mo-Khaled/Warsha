using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Common;
using Warsha.API.Application.DTOs.User;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

public sealed class UserProfilePhotoUploadRequest
{
    public IFormFile File { get; set; } = null!;
}

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class UserController : ControllerBase
{
    private const long MaxProfilePhotoBytes = 5 * 1024 * 1024;
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IUserProfilePhotoService _profilePhotoService;

    public UserController(WarshaDbContext context, ICurrentUserService currentUser, IUserProfilePhotoService profilePhotoService)
    {
        _context = context;
        _currentUser = currentUser;
        _profilePhotoService = profilePhotoService;
    }

    [HttpGet("me")]
    public async Task<ActionResult<UserDto>> GetCurrentUser()
    {
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId)
            ?? throw new KeyNotFoundException("User not found.");

        return Ok(ToDto(user));
    }

    [HttpPut("profile")]
    public async Task<ActionResult<UserDto>> UpdateProfile([FromBody] UpdateProfileRequest request)
    {
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId)
            ?? throw new KeyNotFoundException("User not found.");

        if (request.FullName != null) user.FullName = NameFormatter.CapitalizeWords(request.FullName);
        if (request.NameAr != null) user.NameAr = string.IsNullOrWhiteSpace(request.NameAr) ? null : request.NameAr.Trim();
        if (request.ProfileImage != null) user.ProfileImage = request.ProfileImage;

        await _context.SaveChangesAsync();

        return Ok(ToDto(user));
    }

    [HttpPost("profile/photo")]
    [RequestSizeLimit(MaxProfilePhotoBytes)]
    [Consumes("multipart/form-data")]
    public async Task<ActionResult<UserDto>> UploadProfilePhoto(
        [FromForm] UserProfilePhotoUploadRequest request,
        CancellationToken cancellationToken)
    {
        if (request.File is null)
            throw new InvalidOperationException("A profile photo file is required.");

        await using var stream = request.File.OpenReadStream();
        await _profilePhotoService.UploadAsync(
            _currentUser.UserId,
            new UserProfilePhotoUpload(request.File.FileName, request.File.Length, stream),
            cancellationToken);

        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId)
            ?? throw new KeyNotFoundException("User not found.");
        return Ok(ToDto(user));
    }

    private static UserDto ToDto(User user) => new()
    {
        Id = user.Id,
        Email = user.Email,
        FullName = user.FullName,
        NameAr = user.NameAr,
        Phone = user.Phone,
        ProfileImage = user.ProfileImage,
        Role = user.Role.Name,
        EmailVerified = user.EmailVerified,
        IsActive = user.IsActive,
        AccountClosedAt = user.AccountClosedAt,
        CreatedAt = user.CreatedAt
    };

    // Account closure immediately revokes access while retaining the profile
    // and historical activity for authorised administrators.
    [HttpDelete("account")]
    public async Task<IActionResult> DeleteAccount()
    {
        var user = await _context.Users.FindAsync(_currentUser.UserId)
            ?? throw new KeyNotFoundException("User not found.");

        var closedAt = DateTime.UtcNow;
        user.IsActive = false;
        user.AccountClosedAt = closedAt;
        user.DeletionRequestedAt = closedAt; // legacy admin clients
        await _context.UserSessions
            .Where(session => session.UserId == user.Id && !session.IsRevoked)
            .ExecuteUpdateAsync(setters => setters.SetProperty(
                session => session.IsRevoked,
                true));
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
