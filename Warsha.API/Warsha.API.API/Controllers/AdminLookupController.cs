using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Admin;
using Warsha.API.Application.DTOs.Lookup;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin")]
[Authorize(Roles = "ADMIN")]
public class AdminLookupController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICacheService _cache;
    private readonly ILookupChangeNotifier _lookupChangeNotifier;

    private static readonly string[] LookupCacheKeys =
    {
        "lookup:brands",
        "lookup:transmission-types",
        "lookup:colors",
        "lookup:service-categories",
        "lookup:services",
        "lookup:reminder-types"
    };

    public AdminLookupController(
        WarshaDbContext context,
        ICacheService cache,
        ILookupChangeNotifier lookupChangeNotifier)
    {
        _context = context;
        _cache = cache;
        _lookupChangeNotifier = lookupChangeNotifier;
    }

    private async Task InvalidateLookupCacheAsync(Guid? brandIdForModels = null)
    {
        foreach (var key in LookupCacheKeys)
            await _cache.RemoveAsync(key);

        if (brandIdForModels is Guid brandId)
            await _cache.RemoveAsync($"lookup:models:{brandId}");
    }

    // Brands

    [HttpGet("brands")]
    public async Task<IActionResult> ListBrands()
    {
        var items = await _context.VehicleBrands
            .OrderBy(b => b.Name == "Other" ? 1 : 0).ThenBy(b => b.Name)
            .Select(b => new { b.Id, b.Name }).ToListAsync();
        return Ok(items);
    }

    [HttpPost("brands")]
    public async Task<IActionResult> CreateBrand([FromBody] LookupRequest request)
    {
        if (await _context.VehicleBrands.AnyAsync(b => b.Name == request.Name))
            throw new InvalidOperationException("Brand already exists.");

        var brand = new VehicleBrand { Name = request.Name };
        _context.VehicleBrands.Add(brand);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Brands, LookupChangeActions.Created, brand.Id);
        return Ok(new { brand.Id, brand.Name });
    }

    [HttpPut("brands/{id}")]
    public async Task<IActionResult> UpdateBrand(Guid id, [FromBody] LookupRequest request)
    {
        var brand = await _context.VehicleBrands.FindAsync(id)
            ?? throw new KeyNotFoundException("Brand not found.");
        brand.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Brands, LookupChangeActions.Updated, brand.Id);
        return NoContent();
    }

    [HttpDelete("brands/{id}")]
    public async Task<IActionResult> DeleteBrand(Guid id)
    {
        var brand = await _context.VehicleBrands.FindAsync(id)
            ?? throw new KeyNotFoundException("Brand not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.BrandId == id))
            throw new InvalidOperationException("Cannot delete brand with existing vehicles.");

        _context.VehicleBrands.Remove(brand);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Brands, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    // Models

    [HttpGet("models/count")]
    public async Task<IActionResult> CountModels()
    {
        return Ok(new { count = await _context.VehicleModels.CountAsync() });
    }

    [HttpGet("brands/{brandId}/models")]
    public async Task<IActionResult> ListModels(Guid brandId)
    {
        var items = await _context.VehicleModels.Where(m => m.BrandId == brandId)
            .OrderBy(m => m.Name == "Other" ? 1 : 0).ThenBy(m => m.Name)
            .Select(m => new { m.Id, m.BrandId, m.Name }).ToListAsync();
        return Ok(items);
    }

    [HttpPost("brands/{brandId}/models")]
    public async Task<IActionResult> CreateModel(Guid brandId, [FromBody] LookupRequest request)
    {
        if (!await _context.VehicleBrands.AnyAsync(b => b.Id == brandId))
            throw new KeyNotFoundException("Brand not found.");

        if (await _context.VehicleModels.AnyAsync(m => m.BrandId == brandId && m.Name == request.Name))
            throw new InvalidOperationException("Model already exists for this brand.");

        var model = new VehicleModel { BrandId = brandId, Name = request.Name };
        _context.VehicleModels.Add(model);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync(brandId);
        await NotifyLookupChangedAsync(LookupChangeTypes.Models, LookupChangeActions.Created, model.Id, brandId);
        return Ok(new { model.Id, model.BrandId, model.Name });
    }

    [HttpPut("models/{id}")]
    public async Task<IActionResult> UpdateModel(Guid id, [FromBody] LookupRequest request)
    {
        var model = await _context.VehicleModels.FindAsync(id)
            ?? throw new KeyNotFoundException("Model not found.");
        var brandId = model.BrandId;
        model.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync(brandId);
        await NotifyLookupChangedAsync(LookupChangeTypes.Models, LookupChangeActions.Updated, model.Id, brandId);
        return NoContent();
    }

    [HttpDelete("models/{id}")]
    public async Task<IActionResult> DeleteModel(Guid id)
    {
        var model = await _context.VehicleModels.FindAsync(id)
            ?? throw new KeyNotFoundException("Model not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.ModelId == id))
            throw new InvalidOperationException("Cannot delete model with existing vehicles.");

        var brandId = model.BrandId;
        _context.VehicleModels.Remove(model);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync(brandId);
        await NotifyLookupChangedAsync(LookupChangeTypes.Models, LookupChangeActions.Deleted, id, brandId);
        return NoContent();
    }

    // Transmission Types

    [HttpPost("transmission-types")]
    public async Task<IActionResult> CreateTransmissionType([FromBody] LookupRequest request)
    {
        if (await _context.TransmissionTypes.AnyAsync(t => t.Name == request.Name))
            throw new InvalidOperationException("Transmission type already exists.");

        var transmissionType = new TransmissionType { Name = request.Name };
        _context.TransmissionTypes.Add(transmissionType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.TransmissionTypes, LookupChangeActions.Created, transmissionType.Id);
        return Ok(new { transmissionType.Id, transmissionType.Name });
    }

    [HttpPut("transmission-types/{id}")]
    public async Task<IActionResult> UpdateTransmissionType(Guid id, [FromBody] LookupRequest request)
    {
        var transmissionType = await _context.TransmissionTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Transmission type not found.");
        transmissionType.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.TransmissionTypes, LookupChangeActions.Updated, transmissionType.Id);
        return NoContent();
    }

    [HttpDelete("transmission-types/{id}")]
    public async Task<IActionResult> DeleteTransmissionType(Guid id)
    {
        var transmissionType = await _context.TransmissionTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Transmission type not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.TransmissionTypeId == id))
            throw new InvalidOperationException("Cannot delete transmission type with existing vehicles.");

        _context.TransmissionTypes.Remove(transmissionType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.TransmissionTypes, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    // Colors

    [HttpPost("colors")]
    public async Task<IActionResult> CreateColor([FromBody] LookupRequest request)
    {
        if (await _context.VehicleColors.AnyAsync(c => c.Name == request.Name))
            throw new InvalidOperationException("Color already exists.");

        var color = new VehicleColor { Name = request.Name };
        _context.VehicleColors.Add(color);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Colors, LookupChangeActions.Created, color.Id);
        return Ok(new { color.Id, color.Name });
    }

    [HttpPut("colors/{id}")]
    public async Task<IActionResult> UpdateColor(Guid id, [FromBody] LookupRequest request)
    {
        var color = await _context.VehicleColors.FindAsync(id)
            ?? throw new KeyNotFoundException("Color not found.");
        color.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Colors, LookupChangeActions.Updated, color.Id);
        return NoContent();
    }

    [HttpDelete("colors/{id}")]
    public async Task<IActionResult> DeleteColor(Guid id)
    {
        var color = await _context.VehicleColors.FindAsync(id)
            ?? throw new KeyNotFoundException("Color not found.");

        if (await _context.Vehicles.IgnoreQueryFilters().AnyAsync(v => v.ColorId == id))
            throw new InvalidOperationException("Cannot delete color with existing vehicles.");

        _context.VehicleColors.Remove(color);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Colors, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    // Service Categories

    [HttpPost("service-categories")]
    public async Task<IActionResult> CreateServiceCategory([FromBody] LookupRequest request)
    {
        if (await _context.ServiceCategories.AnyAsync(c => c.Name == request.Name))
            throw new InvalidOperationException("Service category already exists.");

        var category = new ServiceCategory { Name = request.Name };
        _context.ServiceCategories.Add(category);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ServiceCategories, LookupChangeActions.Created, category.Id);
        return Ok(new { category.Id, category.Name });
    }

    [HttpPut("service-categories/{id}")]
    public async Task<IActionResult> UpdateServiceCategory(Guid id, [FromBody] LookupRequest request)
    {
        var category = await _context.ServiceCategories.FindAsync(id)
            ?? throw new KeyNotFoundException("Service category not found.");
        category.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ServiceCategories, LookupChangeActions.Updated, category.Id);
        return NoContent();
    }

    [HttpDelete("service-categories/{id}")]
    public async Task<IActionResult> DeleteServiceCategory(Guid id)
    {
        var category = await _context.ServiceCategories.FindAsync(id)
            ?? throw new KeyNotFoundException("Service category not found.");

        if (await _context.Services.AnyAsync(s => s.CategoryId == id))
            throw new InvalidOperationException("Cannot delete category with existing services.");

        _context.ServiceCategories.Remove(category);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ServiceCategories, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    // Services

    [HttpPost("services")]
    public async Task<IActionResult> CreateService([FromBody] ServiceRequest request)
    {
        if (!await _context.ServiceCategories.AnyAsync(c => c.Id == request.CategoryId))
            throw new KeyNotFoundException("Service category not found.");

        if (await _context.Services.AnyAsync(s => s.CategoryId == request.CategoryId && s.Name == request.Name))
            throw new InvalidOperationException("Service already exists in this category.");

        var service = new Service { CategoryId = request.CategoryId, Name = request.Name, Description = request.Description, IsActive = true };
        _context.Services.Add(service);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Services, LookupChangeActions.Created, service.Id, service.CategoryId);
        return Ok(new { service.Id, service.CategoryId, service.Name, service.Description });
    }

    [HttpPut("services/{id}")]
    public async Task<IActionResult> UpdateService(Guid id, [FromBody] ServiceRequest request)
    {
        var service = await _context.Services.FindAsync(id)
            ?? throw new KeyNotFoundException("Service not found.");
        service.Name = request.Name;
        service.Description = request.Description;
        if (request.CategoryId != Guid.Empty) service.CategoryId = request.CategoryId;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Services, LookupChangeActions.Updated, service.Id, service.CategoryId);
        return NoContent();
    }

    [HttpDelete("services/{id}")]
    public async Task<IActionResult> DeleteService(Guid id)
    {
        var service = await _context.Services.FindAsync(id)
            ?? throw new KeyNotFoundException("Service not found.");

        if (await _context.WorkshopServices.AnyAsync(ws => ws.ServiceId == id))
            throw new InvalidOperationException("Cannot delete service used by workshops.");

        _context.Services.Remove(service);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.Services, LookupChangeActions.Deleted, id, service.CategoryId);
        return NoContent();
    }

    // Reminder Types

    [HttpPost("reminder-types")]
    public async Task<IActionResult> CreateReminderType([FromBody] LookupRequest request)
    {
        if (await _context.ReminderTypes.AnyAsync(r => r.Name == request.Name))
            throw new InvalidOperationException("Reminder type already exists.");

        var reminderType = new ReminderType { Name = request.Name };
        _context.ReminderTypes.Add(reminderType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ReminderTypes, LookupChangeActions.Created, reminderType.Id);
        return Ok(new { reminderType.Id, reminderType.Name });
    }

    [HttpPut("reminder-types/{id}")]
    public async Task<IActionResult> UpdateReminderType(Guid id, [FromBody] LookupRequest request)
    {
        var reminderType = await _context.ReminderTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Reminder type not found.");
        reminderType.Name = request.Name;
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ReminderTypes, LookupChangeActions.Updated, reminderType.Id);
        return NoContent();
    }

    [HttpDelete("reminder-types/{id}")]
    public async Task<IActionResult> DeleteReminderType(Guid id)
    {
        var reminderType = await _context.ReminderTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Reminder type not found.");
        _context.ReminderTypes.Remove(reminderType);
        await _context.SaveChangesAsync();
        await InvalidateLookupCacheAsync();
        await NotifyLookupChangedAsync(LookupChangeTypes.ReminderTypes, LookupChangeActions.Deleted, id);
        return NoContent();
    }

    private Task NotifyLookupChangedAsync(
        string type,
        string action,
        Guid entityId,
        Guid? parentId = null)
    {
        return _lookupChangeNotifier.NotifyLookupChangedAsync(
            new LookupChangedEvent
            {
                Type = type,
                Action = action,
                EntityId = entityId,
                ParentId = parentId
            },
            HttpContext.RequestAborted);
    }
}

