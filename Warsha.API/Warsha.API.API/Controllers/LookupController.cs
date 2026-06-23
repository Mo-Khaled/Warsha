using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Lookup;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[AllowAnonymous]
public class LookupController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICacheService _cache;
    private static readonly TimeSpan LookupCacheDuration = TimeSpan.FromHours(6);

    public LookupController(WarshaDbContext context, ICacheService cache)
    {
        _context = context;
        _cache = cache;
    }

    [HttpGet("brands")]
    public async Task<ActionResult<List<LookupDto>>> GetBrands()
    {
        var result = await _cache.GetOrSetAsync("lookup:brands",
            () => _context.VehicleBrands.OrderBy(b => b.Name)
                .Select(b => new LookupDto { Id = b.Id, Name = b.Name }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }

    [HttpGet("brands/{brandId}/models")]
    public async Task<ActionResult<List<VehicleModelDto>>> GetModelsByBrand(Guid brandId)
    {
        var result = await _cache.GetOrSetAsync($"lookup:models:{brandId}",
            () => _context.VehicleModels.Where(m => m.BrandId == brandId).OrderBy(m => m.Name)
                .Select(m => new VehicleModelDto { Id = m.Id, BrandId = m.BrandId, Name = m.Name }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }

    [HttpGet("fuel-types")]
    public async Task<ActionResult<List<LookupDto>>> GetFuelTypes()
    {
        var result = await _cache.GetOrSetAsync("lookup:fuel-types",
            () => _context.FuelTypes.OrderBy(f => f.Name)
                .Select(f => new LookupDto { Id = f.Id, Name = f.Name }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }

    [HttpGet("transmission-types")]
    public async Task<ActionResult<List<LookupDto>>> GetTransmissionTypes()
    {
        var result = await _cache.GetOrSetAsync("lookup:transmission-types",
            () => _context.TransmissionTypes.OrderBy(t => t.Name)
                .Select(t => new LookupDto { Id = t.Id, Name = t.Name }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }

    [HttpGet("colors")]
    public async Task<ActionResult<List<LookupDto>>> GetColors()
    {
        var result = await _cache.GetOrSetAsync("lookup:colors",
            () => _context.VehicleColors.OrderBy(c => c.Name)
                .Select(c => new LookupDto { Id = c.Id, Name = c.Name }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }

    [HttpGet("service-categories")]
    public async Task<ActionResult<List<LookupDto>>> GetServiceCategories()
    {
        var result = await _cache.GetOrSetAsync("lookup:service-categories",
            () => _context.ServiceCategories.OrderBy(c => c.Name)
                .Select(c => new LookupDto { Id = c.Id, Name = c.Name }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }

    [HttpGet("services")]
    public async Task<ActionResult<List<ServiceDto>>> GetServices()
    {
        var result = await _cache.GetOrSetAsync("lookup:services",
            () => _context.Services.Include(s => s.Category).Where(s => s.IsActive)
                .OrderBy(s => s.Category.Name).ThenBy(s => s.Name)
                .Select(s => new ServiceDto
                {
                    Id = s.Id, CategoryId = s.CategoryId,
                    CategoryName = s.Category.Name, Name = s.Name, Description = s.Description
                }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }

    [HttpGet("reminder-types")]
    public async Task<ActionResult<List<LookupDto>>> GetReminderTypes()
    {
        var result = await _cache.GetOrSetAsync("lookup:reminder-types",
            () => _context.ReminderTypes.OrderBy(r => r.Name)
                .Select(r => new LookupDto { Id = r.Id, Name = r.Name }).ToListAsync(),
            LookupCacheDuration);
        return Ok(result);
    }
}
