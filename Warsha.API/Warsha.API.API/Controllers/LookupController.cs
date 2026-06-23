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
        const string cacheKey = "lookup:brands";
        var cached = await _cache.GetAsync<List<LookupDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var brands = await _context.VehicleBrands
            .OrderBy(b => b.Name)
            .Select(b => new LookupDto { Id = b.Id, Name = b.Name })
            .ToListAsync();

        await _cache.SetAsync(cacheKey, brands, LookupCacheDuration);
        return Ok(brands);
    }

    [HttpGet("brands/{brandId}/models")]
    public async Task<ActionResult<List<VehicleModelDto>>> GetModelsByBrand(Guid brandId)
    {
        var cacheKey = $"lookup:models:{brandId}";
        var cached = await _cache.GetAsync<List<VehicleModelDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var models = await _context.VehicleModels
            .Where(m => m.BrandId == brandId)
            .OrderBy(m => m.Name)
            .Select(m => new VehicleModelDto { Id = m.Id, BrandId = m.BrandId, Name = m.Name })
            .ToListAsync();

        await _cache.SetAsync(cacheKey, models, LookupCacheDuration);
        return Ok(models);
    }

    [HttpGet("fuel-types")]
    public async Task<ActionResult<List<LookupDto>>> GetFuelTypes()
    {
        const string cacheKey = "lookup:fuel-types";
        var cached = await _cache.GetAsync<List<LookupDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var items = await _context.FuelTypes.OrderBy(f => f.Name)
            .Select(f => new LookupDto { Id = f.Id, Name = f.Name }).ToListAsync();

        await _cache.SetAsync(cacheKey, items, LookupCacheDuration);
        return Ok(items);
    }

    [HttpGet("transmission-types")]
    public async Task<ActionResult<List<LookupDto>>> GetTransmissionTypes()
    {
        const string cacheKey = "lookup:transmission-types";
        var cached = await _cache.GetAsync<List<LookupDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var items = await _context.TransmissionTypes.OrderBy(t => t.Name)
            .Select(t => new LookupDto { Id = t.Id, Name = t.Name }).ToListAsync();

        await _cache.SetAsync(cacheKey, items, LookupCacheDuration);
        return Ok(items);
    }

    [HttpGet("colors")]
    public async Task<ActionResult<List<LookupDto>>> GetColors()
    {
        const string cacheKey = "lookup:colors";
        var cached = await _cache.GetAsync<List<LookupDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var items = await _context.VehicleColors.OrderBy(c => c.Name)
            .Select(c => new LookupDto { Id = c.Id, Name = c.Name }).ToListAsync();

        await _cache.SetAsync(cacheKey, items, LookupCacheDuration);
        return Ok(items);
    }

    [HttpGet("service-categories")]
    public async Task<ActionResult<List<LookupDto>>> GetServiceCategories()
    {
        const string cacheKey = "lookup:service-categories";
        var cached = await _cache.GetAsync<List<LookupDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var items = await _context.ServiceCategories.OrderBy(c => c.Name)
            .Select(c => new LookupDto { Id = c.Id, Name = c.Name }).ToListAsync();

        await _cache.SetAsync(cacheKey, items, LookupCacheDuration);
        return Ok(items);
    }

    [HttpGet("services")]
    public async Task<ActionResult<List<ServiceDto>>> GetServices()
    {
        const string cacheKey = "lookup:services";
        var cached = await _cache.GetAsync<List<ServiceDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var items = await _context.Services
            .Include(s => s.Category)
            .Where(s => s.IsActive)
            .OrderBy(s => s.Category.Name).ThenBy(s => s.Name)
            .Select(s => new ServiceDto
            {
                Id = s.Id, CategoryId = s.CategoryId,
                CategoryName = s.Category.Name, Name = s.Name, Description = s.Description
            }).ToListAsync();

        await _cache.SetAsync(cacheKey, items, LookupCacheDuration);
        return Ok(items);
    }

    [HttpGet("reminder-types")]
    public async Task<ActionResult<List<LookupDto>>> GetReminderTypes()
    {
        const string cacheKey = "lookup:reminder-types";
        var cached = await _cache.GetAsync<List<LookupDto>>(cacheKey);
        if (cached is not null) return Ok(cached);

        var items = await _context.ReminderTypes.OrderBy(r => r.Name)
            .Select(r => new LookupDto { Id = r.Id, Name = r.Name }).ToListAsync();

        await _cache.SetAsync(cacheKey, items, LookupCacheDuration);
        return Ok(items);
    }
}
