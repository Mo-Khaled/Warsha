using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Notification;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class NotificationController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public NotificationController(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    [HttpGet]
    public async Task<ActionResult<List<NotificationDto>>> List()
    {
        var notifications = await _context.Notifications
            .Where(n => n.UserId == _currentUser.UserId)
            .OrderByDescending(n => n.CreatedAt)
            .Select(n => new NotificationDto
            {
                Id = n.Id, Type = n.Type.ToString(), Title = n.Title,
                Message = n.Message, IsRead = n.IsRead, CreatedAt = n.CreatedAt,
                EventKey = n.EventKey, ReferenceId = n.ReferenceId
            }).ToListAsync();
        return Ok(notifications);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<NotificationDto>> Get(Guid id)
    {
        var n = await _context.Notifications.FirstOrDefaultAsync(x => x.Id == id)
            ?? throw new KeyNotFoundException("Notification not found.");

        return Ok(new NotificationDto
        {
            Id = n.Id, Type = n.Type.ToString(), Title = n.Title,
            Message = n.Message, IsRead = n.IsRead, CreatedAt = n.CreatedAt,
                EventKey = n.EventKey, ReferenceId = n.ReferenceId
        });
    }

    [HttpPost("{id}/read")]
    public async Task<IActionResult> MarkAsRead(Guid id)
    {
        var n = await _context.Notifications.FirstOrDefaultAsync(x => x.Id == id)
            ?? throw new KeyNotFoundException("Notification not found.");

        n.IsRead = true;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("read-all")]
    public async Task<IActionResult> MarkAllAsRead()
    {
        var notifications = await _context.Notifications
            .Where(n => n.UserId == _currentUser.UserId && !n.IsRead)
            .ToListAsync();

        foreach (var n in notifications)
            n.IsRead = true;

        await _context.SaveChangesAsync();
        return NoContent();
    }
}
