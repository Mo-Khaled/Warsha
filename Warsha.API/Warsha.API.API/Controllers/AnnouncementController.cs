using Warsha.API.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Announcement;
using Warsha.API.Application.Exceptions;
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
    private readonly ICustomerVehicleBrandService _brandVisibility;

    /// <summary>Promotions a workshop can have running at the same time.</summary>
    public const int MaxActivePromotions = 3;

    public AnnouncementController(
        WarshaDbContext context,
        ICurrentUserService currentUser,
        ICustomerVehicleBrandService brandVisibility)
    {
        _context = context;
        _currentUser = currentUser;
        _brandVisibility = brandVisibility;
    }

    [HttpGet]
    public async Task<ActionResult<List<AnnouncementDto>>> List(
        [FromQuery] string? type, [FromQuery] Guid? workshopId)
    {
        var now = DateTime.UtcNow;
        var query = _context.Announcements.Where(a => a.IsActive && (a.ValidUntil == null || a.ValidUntil >= now));

        if (workshopId.HasValue)
        {
            query = query.Where(a => a.WorkshopId == workshopId);
        }
        else
        {
            // Admin-created announcements (WorkshopId == null) always show.
            // Workshop-owner promotions only show if the workshop is
            // approved/active and visible to this customer's car brand(s).
            var brandIds = await _brandVisibility.GetVisibleBrandIdsAsync();
            query = query.Include(a => a.Workshop).ThenInclude(w => w!.WorkshopBrands)
                .Where(a => a.WorkshopId == null ||
                    (a.Workshop!.ApprovalStatus == ApprovalStatus.APPROVED && a.Workshop.IsActive &&
                     (a.Workshop.ServesAllBrands || brandIds == null ||
                      a.Workshop.WorkshopBrands.Any(wb => brandIds.Contains(wb.BrandId)))));
        }

        if (!string.IsNullOrWhiteSpace(type) && Enum.TryParse<AnnouncementType>(type, out var parsedType))
            query = query.Where(a => a.Type == parsedType);

        // Warsha's own announcements first, in the admin's order. Workshop
        // promotions follow, newest first: an owner sets DisplayOrder for his
        // own list only, never to jump above everyone else on Home.
        var announcements = await query
            .OrderBy(a => a.WorkshopId != null)
            .ThenBy(a => a.WorkshopId == null ? a.DisplayOrder : 0)
            .ThenByDescending(a => a.CreatedAt)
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
        ContactInfoFilter.EnsureNone(request.Title, request.Body);
        var workshop = await GetOwnedWorkshopAsync();
        if (request.IsActive)
            await EnsurePromotionRoomAsync(workshop.Id, exceptId: null);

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
        ContactInfoFilter.EnsureNone(request.Title, request.Body);
        var workshop = await GetOwnedWorkshopAsync();
        var announcement = await GetOwnedAnnouncementAsync(id, workshop.Id);
        if (request.IsActive && !announcement.IsActive)
            await EnsurePromotionRoomAsync(workshop.Id, exceptId: id);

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

    private async Task EnsurePromotionRoomAsync(Guid workshopId, Guid? exceptId)
    {
        var now = DateTime.UtcNow;
        var running = await _context.Announcements.CountAsync(a => a.WorkshopId == workshopId && a.IsActive
            && a.Id != exceptId && (a.ValidUntil == null || a.ValidUntil >= now));
        if (running >= MaxActivePromotions)
            throw new ApiException(409, ApiErrorCodes.PromotionLimitReached,
                $"You can run up to {MaxActivePromotions} offers at once. Turn one off first.");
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
