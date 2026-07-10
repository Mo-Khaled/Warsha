using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Announcement;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class AnnouncementController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public AnnouncementController(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    [HttpGet]
    public async Task<ActionResult<List<AnnouncementDto>>> List(
        [FromQuery] string? type, [FromQuery] Guid? workshopId)
    {
        var query = _context.Announcements.Where(a => a.IsActive);

        query = workshopId.HasValue
            ? query.Where(a => a.WorkshopId == workshopId)
            : query.Where(a => a.WorkshopId == null);

        if (!string.IsNullOrWhiteSpace(type) && Enum.TryParse<AnnouncementType>(type, out var parsedType))
            query = query.Where(a => a.Type == parsedType);

        var announcements = await query
            .OrderBy(a => a.DisplayOrder).ThenByDescending(a => a.CreatedAt)
            .ToListAsync();

        return Ok(announcements.Select(ToDto).ToList());
    }

    [HttpGet("mine")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<List<AnnouncementDto>>> ListMine()
    {
        var workshop = await GetOwnedWorkshopAsync();

        var announcements = await _context.Announcements
            .Where(a => a.WorkshopId == workshop.Id)
            .OrderBy(a => a.DisplayOrder).ThenByDescending(a => a.CreatedAt)
            .ToListAsync();

        return Ok(announcements.Select(ToDto).ToList());
    }

    [HttpPost("mine")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<AnnouncementDto>> CreateMine([FromBody] WorkshopAnnouncementRequest request)
    {
        var workshop = await GetOwnedWorkshopAsync();

        var announcement = new Announcement
        {
            Type = AnnouncementType.PROMOTION,
            Title = request.Title,
            Body = request.Body,
            WorkshopId = workshop.Id,
            WorkshopName = workshop.Name,
            ValidUntil = request.ValidUntil,
            IsActive = request.IsActive,
            DisplayOrder = request.DisplayOrder
        };

        _context.Announcements.Add(announcement);
        await _context.SaveChangesAsync();
        return Ok(ToDto(announcement));
    }

    [HttpPut("mine/{id}")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<AnnouncementDto>> UpdateMine(
        Guid id, [FromBody] WorkshopAnnouncementRequest request)
    {
        var workshop = await GetOwnedWorkshopAsync();
        var announcement = await GetOwnedAnnouncementAsync(id, workshop.Id);

        announcement.Title = request.Title;
        announcement.Body = request.Body;
        announcement.ValidUntil = request.ValidUntil;
        announcement.IsActive = request.IsActive;
        announcement.DisplayOrder = request.DisplayOrder;

        await _context.SaveChangesAsync();
        return Ok(ToDto(announcement));
    }

    [HttpDelete("mine/{id}")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> DeleteMine(Guid id)
    {
        var workshop = await GetOwnedWorkshopAsync();
        var announcement = await GetOwnedAnnouncementAsync(id, workshop.Id);

        _context.Announcements.Remove(announcement);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    private async Task<Workshop> GetOwnedWorkshopAsync() =>
        await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("You don't have a workshop.");

    private async Task<Announcement> GetOwnedAnnouncementAsync(Guid id, Guid workshopId) =>
        await _context.Announcements.FirstOrDefaultAsync(a => a.Id == id && a.WorkshopId == workshopId)
            ?? throw new KeyNotFoundException("Announcement not found.");

    private static AnnouncementDto ToDto(Announcement a) => new()
    {
        Id = a.Id, Type = a.Type.ToString(), Title = a.Title, Body = a.Body,
        WorkshopName = a.WorkshopName, WorkshopId = a.WorkshopId, ValidUntil = a.ValidUntil,
        IsActive = a.IsActive, DisplayOrder = a.DisplayOrder, CreatedAt = a.CreatedAt
    };
}
