using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Common;
using Warsha.API.Application.DTOs.User;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class UserController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public UserController(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    [HttpGet("me")]
    public async Task<ActionResult<UserDto>> GetCurrentUser()
    {
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId)
            ?? throw new KeyNotFoundException("User not found.");

        return Ok(new UserDto
        {
            Id = user.Id,
            Email = user.Email,
            FullName = user.FullName,
            Phone = user.Phone,
            ProfileImage = user.ProfileImage,
            Role = user.Role.Name,
            EmailVerified = user.EmailVerified,
            IsActive = user.IsActive,
            CreatedAt = user.CreatedAt
        });
    }

    [HttpPut("profile")]
    public async Task<ActionResult<UserDto>> UpdateProfile([FromBody] UpdateProfileRequest request)
    {
        var user = await _context.Users
            .Include(u => u.Role)
            .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId)
            ?? throw new KeyNotFoundException("User not found.");

        if (request.FullName != null) user.FullName = NameFormatter.CapitalizeWords(request.FullName);
        if (request.ProfileImage != null) user.ProfileImage = request.ProfileImage;

        await _context.SaveChangesAsync();

        return Ok(new UserDto
        {
            Id = user.Id,
            Email = user.Email,
            FullName = user.FullName,
            Phone = user.Phone,
            ProfileImage = user.ProfileImage,
            Role = user.Role.Name,
            EmailVerified = user.EmailVerified,
            IsActive = user.IsActive,
            CreatedAt = user.CreatedAt
        });
    }

    // Deletion is not instant: it's queued for an admin to review, then the
    // admin actually deactivates the account (see AdminUserController). This
    // keeps IsActive reserved for admin ban/disable, so the two states never
    // collide.
    [HttpDelete("account")]
    public async Task<IActionResult> DeleteAccount()
    {
        var user = await _context.Users.FindAsync(_currentUser.UserId)
            ?? throw new KeyNotFoundException("User not found.");

        user.DeletionRequestedAt = DateTime.UtcNow;
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
