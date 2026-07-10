using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Announcement;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin/announcements")]
[Authorize(Roles = "ADMIN")]
public class AdminAnnouncementController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly IAuditService _audit;

    public AdminAnnouncementController(WarshaDbContext context, IAuditService audit)
    {
        _context = context;
        _audit = audit;
    }

    [HttpGet]
    public async Task<ActionResult<List<AnnouncementDto>>> List()
    {
        var announcements = await _context.Announcements
            .OrderBy(a => a.DisplayOrder).ThenByDescending(a => a.CreatedAt)
            .ToListAsync();
        return Ok(announcements.Select(ToDto).ToList());
    }

    [HttpPost]
    public async Task<ActionResult<AnnouncementDto>> Create([FromBody] AnnouncementRequest request)
    {
        if (!Enum.TryParse<AnnouncementType>(request.Type, out var type))
            throw new InvalidOperationException("Invalid announcement type.");

        var announcement = new Announcement
        {
            Type = type, Title = request.Title, Body = request.Body,
            WorkshopName = request.WorkshopName, ValidUntil = request.ValidUntil,
            IsActive = request.IsActive, DisplayOrder = request.DisplayOrder
        };

        _context.Announcements.Add(announcement);
        await _context.SaveChangesAsync();
        await _audit.LogAsync("CreateAnnouncement", "Announcement", announcement.Id);
        return Ok(ToDto(announcement));
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<AnnouncementDto>> Update(Guid id, [FromBody] AnnouncementRequest request)
    {
        if (!Enum.TryParse<AnnouncementType>(request.Type, out var type))
            throw new InvalidOperationException("Invalid announcement type.");

        var announcement = await _context.Announcements.FindAsync(id)
            ?? throw new KeyNotFoundException("Announcement not found.");

        announcement.Type = type;
        announcement.Title = request.Title;
        announcement.Body = request.Body;
        announcement.WorkshopName = request.WorkshopName;
        announcement.ValidUntil = request.ValidUntil;
        announcement.IsActive = request.IsActive;
        announcement.DisplayOrder = request.DisplayOrder;

        await _context.SaveChangesAsync();
        await _audit.LogAsync("UpdateAnnouncement", "Announcement", id);
        return Ok(ToDto(announcement));
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var announcement = await _context.Announcements.FindAsync(id)
            ?? throw new KeyNotFoundException("Announcement not found.");

        _context.Announcements.Remove(announcement);
        await _context.SaveChangesAsync();
        await _audit.LogAsync("DeleteAnnouncement", "Announcement", id);
        return NoContent();
    }

    private static AnnouncementDto ToDto(Announcement a) => new()
    {
        Id = a.Id, Type = a.Type.ToString(), Title = a.Title, Body = a.Body,
        WorkshopName = a.WorkshopName, ValidUntil = a.ValidUntil,
        IsActive = a.IsActive, DisplayOrder = a.DisplayOrder, CreatedAt = a.CreatedAt
    };
}
