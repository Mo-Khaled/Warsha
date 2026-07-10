using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Announcement;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class AnnouncementController : ControllerBase
{
    private readonly WarshaDbContext _context;

    public AnnouncementController(WarshaDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<List<AnnouncementDto>>> List([FromQuery] string? type)
    {
        var query = _context.Announcements.Where(a => a.IsActive);

        if (!string.IsNullOrWhiteSpace(type) && Enum.TryParse<AnnouncementType>(type, out var parsedType))
            query = query.Where(a => a.Type == parsedType);

        var result = await query
            .OrderBy(a => a.DisplayOrder).ThenByDescending(a => a.CreatedAt)
            .Select(a => new AnnouncementDto
            {
                Id = a.Id, Type = a.Type.ToString(), Title = a.Title, Body = a.Body,
                WorkshopName = a.WorkshopName, ValidUntil = a.ValidUntil,
                IsActive = a.IsActive, DisplayOrder = a.DisplayOrder, CreatedAt = a.CreatedAt
            }).ToListAsync();

        return Ok(result);
    }
}
