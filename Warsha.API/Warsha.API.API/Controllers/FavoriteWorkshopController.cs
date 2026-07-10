using System.Linq.Expressions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Favorite;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "CUSTOMER")]
public class FavoriteWorkshopController : ControllerBase
{
    private static readonly Expression<Func<FavoriteWorkshop, FavoriteWorkshopDto>> ToDto = f => new FavoriteWorkshopDto
    {
        Id = f.Id,
        WorkshopId = f.WorkshopId,
        WorkshopName = f.Workshop.Name,
        Address = f.Workshop.Street != null && f.Workshop.City != null
            ? $"{f.Workshop.Street}, {f.Workshop.City}"
            : f.Workshop.Street ?? f.Workshop.City,
        RatingAverage = f.Workshop.RatingAverage,
        ReviewCount = f.Workshop.ReviewCount,
        IsOpen = f.Workshop.IsOpen,
        CreatedAt = f.CreatedAt
    };

    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public FavoriteWorkshopController(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    [HttpGet]
    public async Task<ActionResult<List<FavoriteWorkshopDto>>> ListMyFavorites()
    {
        var favorites = await _context.FavoriteWorkshops
            .Where(f => f.CustomerId == _currentUser.UserId)
            .Select(ToDto)
            .ToListAsync();
        return Ok(favorites);
    }

    [HttpPost("{workshopId}")]
    public async Task<ActionResult<FavoriteWorkshopDto>> AddFavorite(Guid workshopId)
    {
        var workshopExists = await _context.Workshops.AnyAsync(w => w.Id == workshopId);
        if (!workshopExists)
            throw new KeyNotFoundException("Workshop not found.");

        var alreadyFavorited = await _context.FavoriteWorkshops
            .AnyAsync(f => f.CustomerId == _currentUser.UserId && f.WorkshopId == workshopId);
        if (alreadyFavorited)
            throw new InvalidOperationException("Workshop is already in your favorites.");

        var favorite = new FavoriteWorkshop
        {
            CustomerId = _currentUser.UserId,
            WorkshopId = workshopId
        };

        _context.FavoriteWorkshops.Add(favorite);
        await _context.SaveChangesAsync();

        return Ok(await _context.FavoriteWorkshops
            .Where(f => f.Id == favorite.Id)
            .Select(ToDto)
            .FirstAsync());
    }

    [HttpDelete("{workshopId}")]
    public async Task<IActionResult> RemoveFavorite(Guid workshopId)
    {
        var favorite = await _context.FavoriteWorkshops
            .FirstOrDefaultAsync(f => f.CustomerId == _currentUser.UserId && f.WorkshopId == workshopId)
            ?? throw new KeyNotFoundException("Workshop is not in your favorites.");

        _context.FavoriteWorkshops.Remove(favorite);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
