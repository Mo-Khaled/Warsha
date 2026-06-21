using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Lookup;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[AllowAnonymous]
public class LookupController : ControllerBase
{
    private readonly WarshaDbContext _context;

    public LookupController(WarshaDbContext context)
    {
        _context = context;
    }

    [HttpGet("brands")]
    public async Task<ActionResult<List<LookupDto>>> GetBrands()
    {
        var brands = await _context.VehicleBrands
            .OrderBy(b => b.Name)
            .Select(b => new LookupDto { Id = b.Id, Name = b.Name })
            .ToListAsync();
        return Ok(brands);
    }

    [HttpGet("brands/{brandId}/models")]
    public async Task<ActionResult<List<VehicleModelDto>>> GetModelsByBrand(Guid brandId)
    {
        var models = await _context.VehicleModels
            .Where(m => m.BrandId == brandId)
            .OrderBy(m => m.Name)
            .Select(m => new VehicleModelDto { Id = m.Id, BrandId = m.BrandId, Name = m.Name })
            .ToListAsync();
        return Ok(models);
    }

    [HttpGet("fuel-types")]
    public async Task<ActionResult<List<LookupDto>>> GetFuelTypes()
    {
        var items = await _context.FuelTypes.OrderBy(f => f.Name)
            .Select(f => new LookupDto { Id = f.Id, Name = f.Name }).ToListAsync();
        return Ok(items);
    }

    [HttpGet("transmission-types")]
    public async Task<ActionResult<List<LookupDto>>> GetTransmissionTypes()
    {
        var items = await _context.TransmissionTypes.OrderBy(t => t.Name)
            .Select(t => new LookupDto { Id = t.Id, Name = t.Name }).ToListAsync();
        return Ok(items);
    }

    [HttpGet("colors")]
    public async Task<ActionResult<List<LookupDto>>> GetColors()
    {
        var items = await _context.VehicleColors.OrderBy(c => c.Name)
            .Select(c => new LookupDto { Id = c.Id, Name = c.Name }).ToListAsync();
        return Ok(items);
    }

    [HttpGet("service-categories")]
    public async Task<ActionResult<List<LookupDto>>> GetServiceCategories()
    {
        var items = await _context.ServiceCategories.OrderBy(c => c.Name)
            .Select(c => new LookupDto { Id = c.Id, Name = c.Name }).ToListAsync();
        return Ok(items);
    }

    [HttpGet("services")]
    public async Task<ActionResult<List<ServiceDto>>> GetServices()
    {
        var items = await _context.Services
            .Include(s => s.Category)
            .Where(s => s.IsActive)
            .OrderBy(s => s.Category.Name).ThenBy(s => s.Name)
            .Select(s => new ServiceDto
            {
                Id = s.Id, CategoryId = s.CategoryId,
                CategoryName = s.Category.Name, Name = s.Name, Description = s.Description
            }).ToListAsync();
        return Ok(items);
    }

    [HttpGet("reminder-types")]
    public async Task<ActionResult<List<LookupDto>>> GetReminderTypes()
    {
        var items = await _context.ReminderTypes.OrderBy(r => r.Name)
            .Select(r => new LookupDto { Id = r.Id, Name = r.Name }).ToListAsync();
        return Ok(items);
    }
}
