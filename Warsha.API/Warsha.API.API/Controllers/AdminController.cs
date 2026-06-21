using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Notification;
using Warsha.API.Application.DTOs.User;
using Warsha.API.Application.DTOs.Workshop;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "ADMIN")]
public class AdminController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public AdminController(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    // Workshop Administration

    [HttpGet("workshops")]
    public async Task<ActionResult<List<WorkshopDto>>> ListWorkshops()
    {
        var workshops = await _context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.Photos)
            .OrderByDescending(w => w.CreatedAt)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description, Phone = w.Phone,
                Address = w.Address, Latitude = w.Latitude, Longitude = w.Longitude,
                RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
                ApprovalStatus = w.ApprovalStatus.ToString(), IsActive = w.IsActive, IsOpen = w.IsOpen,
                Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
                Photos = w.Photos.Select(p => p.Url).ToList(),
                CreatedAt = w.CreatedAt
            }).ToListAsync();
        return Ok(workshops);
    }

    [HttpGet("workshops/pending")]
    public async Task<ActionResult<List<WorkshopDto>>> ListPendingWorkshops()
    {
        var workshops = await _context.Workshops
            .Include(w => w.Owner)
            .Where(w => w.ApprovalStatus == ApprovalStatus.PENDING)
            .OrderBy(w => w.CreatedAt)
            .Select(w => new WorkshopDto
            {
                Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
                Name = w.Name, Description = w.Description, Phone = w.Phone,
                Address = w.Address, ApprovalStatus = w.ApprovalStatus.ToString(),
                IsActive = w.IsActive, CreatedAt = w.CreatedAt
            }).ToListAsync();
        return Ok(workshops);
    }

    [HttpPost("workshops/{id}/approve")]
    public async Task<IActionResult> ApproveWorkshop(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.APPROVED;
        workshop.IsActive = true;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.APPROVED
        });

        _context.Notifications.Add(new Notification
        {
            UserId = workshop.OwnerId, Type = NotificationType.SYSTEM,
            Title = "Workshop Approved", Message = "Your workshop has been approved and is now visible."
        });

        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("workshops/{id}/reject")]
    public async Task<IActionResult> RejectWorkshop(Guid id, [FromBody] string? notes)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.REJECTED;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.REJECTED, Notes = notes
        });

        _context.Notifications.Add(new Notification
        {
            UserId = workshop.OwnerId, Type = NotificationType.SYSTEM,
            Title = "Workshop Rejected", Message = notes ?? "Your workshop registration has been rejected."
        });

        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("workshops/{id}/suspend")]
    public async Task<IActionResult> SuspendWorkshop(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.SUSPENDED;
        workshop.IsActive = false;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.SUSPENDED
        });

        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("workshops/{id}/restore")]
    public async Task<IActionResult> RestoreWorkshop(Guid id)
    {
        var workshop = await _context.Workshops.FindAsync(id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        workshop.ApprovalStatus = ApprovalStatus.APPROVED;
        workshop.IsActive = true;

        _context.WorkshopApprovals.Add(new WorkshopApproval
        {
            WorkshopId = id, AdminId = _currentUser.UserId,
            Decision = ApprovalStatus.APPROVED, Notes = "Restored"
        });

        await _context.SaveChangesAsync();
        return NoContent();
    }

    // Workshop Pending Updates

    [HttpGet("workshops/pending-updates")]
    public async Task<IActionResult> ListPendingUpdates()
    {
        var updates = await _context.WorkshopPendingUpdates
            .Include(u => u.Workshop)
            .Where(u => u.Status == ApprovalStatus.PENDING)
            .OrderBy(u => u.CreatedAt)
            .Select(u => new
            {
                u.Id, u.WorkshopId, WorkshopName = u.Workshop.Name,
                u.FieldName, u.OldValue, u.NewValue, u.CreatedAt
            }).ToListAsync();
        return Ok(updates);
    }

    [HttpPost("workshops/pending-updates/{id}/approve")]
    public async Task<IActionResult> ApproveUpdate(Guid id)
    {
        var update = await _context.WorkshopPendingUpdates
            .Include(u => u.Workshop)
            .FirstOrDefaultAsync(u => u.Id == id)
            ?? throw new KeyNotFoundException("Pending update not found.");

        var workshop = update.Workshop;
        switch (update.FieldName)
        {
            case "Name": workshop.Name = update.NewValue!; break;
            case "Description": workshop.Description = update.NewValue; break;
            case "Phone": workshop.Phone = update.NewValue; break;
            case "Address": workshop.Address = update.NewValue; break;
        }

        update.Status = ApprovalStatus.APPROVED;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("workshops/pending-updates/{id}/reject")]
    public async Task<IActionResult> RejectUpdate(Guid id)
    {
        var update = await _context.WorkshopPendingUpdates.FindAsync(id)
            ?? throw new KeyNotFoundException("Pending update not found.");

        update.Status = ApprovalStatus.REJECTED;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // User Administration

    [HttpGet("users")]
    public async Task<ActionResult<List<UserDto>>> ListUsers()
    {
        var users = await _context.Users
            .Include(u => u.Role)
            .OrderByDescending(u => u.CreatedAt)
            .Select(u => new UserDto
            {
                Id = u.Id, Email = u.Email, FullName = u.FullName,
                Phone = u.Phone, ProfileImage = u.ProfileImage,
                Role = u.Role.Name, EmailVerified = u.EmailVerified, IsActive = u.IsActive, CreatedAt = u.CreatedAt
            }).ToListAsync();
        return Ok(users);
    }

    [HttpPost("users/{id}/disable")]
    public async Task<IActionResult> DisableUser(Guid id)
    {
        var user = await _context.Users.FindAsync(id)
            ?? throw new KeyNotFoundException("User not found.");
        user.IsActive = false;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("users/{id}/enable")]
    public async Task<IActionResult> EnableUser(Guid id)
    {
        var user = await _context.Users.FindAsync(id)
            ?? throw new KeyNotFoundException("User not found.");
        user.IsActive = true;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // Review Administration

    [HttpDelete("reviews/{id}")]
    public async Task<IActionResult> DeleteReview(Guid id)
    {
        var review = await _context.Reviews.FindAsync(id)
            ?? throw new KeyNotFoundException("Review not found.");

        var workshopId = review.WorkshopId;
        _context.Reviews.Remove(review);
        await _context.SaveChangesAsync();

        var workshop = await _context.Workshops.FindAsync(workshopId);
        if (workshop != null)
        {
            var reviews = await _context.Reviews.Where(r => r.WorkshopId == workshopId).ToListAsync();
            workshop.ReviewCount = reviews.Count;
            workshop.RatingAverage = reviews.Count > 0 ? reviews.Average(r => r.Rating) : 0;
            await _context.SaveChangesAsync();
        }

        return NoContent();
    }

    // Broadcast Notification

    [HttpPost("notifications/broadcast")]
    public async Task<IActionResult> BroadcastNotification([FromBody] BroadcastRequest request)
    {
        var users = await _context.Users.Where(u => u.IsActive).Select(u => u.Id).ToListAsync();

        foreach (var userId in users)
        {
            _context.Notifications.Add(new Notification
            {
                UserId = userId,
                Type = Enum.TryParse<NotificationType>(request.Type, true, out var type) ? type : NotificationType.SYSTEM,
                Title = request.Title,
                Message = request.Message
            });
        }

        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Brands ──

    [HttpGet("brands")]
    public async Task<IActionResult> ListBrands()
    {
        var items = await _context.VehicleBrands.OrderBy(b => b.Name)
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
        return Ok(new { brand.Id, brand.Name });
    }

    [HttpPut("brands/{id}")]
    public async Task<IActionResult> UpdateBrand(Guid id, [FromBody] LookupRequest request)
    {
        var brand = await _context.VehicleBrands.FindAsync(id)
            ?? throw new KeyNotFoundException("Brand not found.");
        brand.Name = request.Name;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("brands/{id}")]
    public async Task<IActionResult> DeleteBrand(Guid id)
    {
        var brand = await _context.VehicleBrands.FindAsync(id)
            ?? throw new KeyNotFoundException("Brand not found.");

        if (await _context.Vehicles.AnyAsync(v => v.BrandId == id))
            throw new InvalidOperationException("Cannot delete brand with existing vehicles.");

        _context.VehicleBrands.Remove(brand);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Models ──

    [HttpGet("brands/{brandId}/models")]
    public async Task<IActionResult> ListModels(Guid brandId)
    {
        var items = await _context.VehicleModels.Where(m => m.BrandId == brandId)
            .OrderBy(m => m.Name).Select(m => new { m.Id, m.BrandId, m.Name }).ToListAsync();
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
        return Ok(new { model.Id, model.BrandId, model.Name });
    }

    [HttpPut("models/{id}")]
    public async Task<IActionResult> UpdateModel(Guid id, [FromBody] LookupRequest request)
    {
        var model = await _context.VehicleModels.FindAsync(id)
            ?? throw new KeyNotFoundException("Model not found.");
        model.Name = request.Name;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("models/{id}")]
    public async Task<IActionResult> DeleteModel(Guid id)
    {
        var model = await _context.VehicleModels.FindAsync(id)
            ?? throw new KeyNotFoundException("Model not found.");

        if (await _context.Vehicles.AnyAsync(v => v.ModelId == id))
            throw new InvalidOperationException("Cannot delete model with existing vehicles.");

        _context.VehicleModels.Remove(model);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Fuel Types ──

    [HttpPost("fuel-types")]
    public async Task<IActionResult> CreateFuelType([FromBody] LookupRequest request)
    {
        if (await _context.FuelTypes.AnyAsync(f => f.Name == request.Name))
            throw new InvalidOperationException("Fuel type already exists.");

        var item = new FuelType { Name = request.Name };
        _context.FuelTypes.Add(item);
        await _context.SaveChangesAsync();
        return Ok(new { item.Id, item.Name });
    }

    [HttpPut("fuel-types/{id}")]
    public async Task<IActionResult> UpdateFuelType(Guid id, [FromBody] LookupRequest request)
    {
        var item = await _context.FuelTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Fuel type not found.");
        item.Name = request.Name;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("fuel-types/{id}")]
    public async Task<IActionResult> DeleteFuelType(Guid id)
    {
        var item = await _context.FuelTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Fuel type not found.");

        if (await _context.Vehicles.AnyAsync(v => v.FuelTypeId == id))
            throw new InvalidOperationException("Cannot delete fuel type with existing vehicles.");

        _context.FuelTypes.Remove(item);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Transmission Types ──

    [HttpPost("transmission-types")]
    public async Task<IActionResult> CreateTransmissionType([FromBody] LookupRequest request)
    {
        if (await _context.TransmissionTypes.AnyAsync(t => t.Name == request.Name))
            throw new InvalidOperationException("Transmission type already exists.");

        var item = new TransmissionType { Name = request.Name };
        _context.TransmissionTypes.Add(item);
        await _context.SaveChangesAsync();
        return Ok(new { item.Id, item.Name });
    }

    [HttpPut("transmission-types/{id}")]
    public async Task<IActionResult> UpdateTransmissionType(Guid id, [FromBody] LookupRequest request)
    {
        var item = await _context.TransmissionTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Transmission type not found.");
        item.Name = request.Name;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("transmission-types/{id}")]
    public async Task<IActionResult> DeleteTransmissionType(Guid id)
    {
        var item = await _context.TransmissionTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Transmission type not found.");

        if (await _context.Vehicles.AnyAsync(v => v.TransmissionTypeId == id))
            throw new InvalidOperationException("Cannot delete transmission type with existing vehicles.");

        _context.TransmissionTypes.Remove(item);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Colors ──

    [HttpPost("colors")]
    public async Task<IActionResult> CreateColor([FromBody] LookupRequest request)
    {
        if (await _context.VehicleColors.AnyAsync(c => c.Name == request.Name))
            throw new InvalidOperationException("Color already exists.");

        var item = new VehicleColor { Name = request.Name };
        _context.VehicleColors.Add(item);
        await _context.SaveChangesAsync();
        return Ok(new { item.Id, item.Name });
    }

    [HttpPut("colors/{id}")]
    public async Task<IActionResult> UpdateColor(Guid id, [FromBody] LookupRequest request)
    {
        var item = await _context.VehicleColors.FindAsync(id)
            ?? throw new KeyNotFoundException("Color not found.");
        item.Name = request.Name;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("colors/{id}")]
    public async Task<IActionResult> DeleteColor(Guid id)
    {
        var item = await _context.VehicleColors.FindAsync(id)
            ?? throw new KeyNotFoundException("Color not found.");

        if (await _context.Vehicles.AnyAsync(v => v.ColorId == id))
            throw new InvalidOperationException("Cannot delete color with existing vehicles.");

        _context.VehicleColors.Remove(item);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Service Categories ──

    [HttpPost("service-categories")]
    public async Task<IActionResult> CreateServiceCategory([FromBody] LookupRequest request)
    {
        if (await _context.ServiceCategories.AnyAsync(c => c.Name == request.Name))
            throw new InvalidOperationException("Service category already exists.");

        var item = new ServiceCategory { Name = request.Name };
        _context.ServiceCategories.Add(item);
        await _context.SaveChangesAsync();
        return Ok(new { item.Id, item.Name });
    }

    [HttpPut("service-categories/{id}")]
    public async Task<IActionResult> UpdateServiceCategory(Guid id, [FromBody] LookupRequest request)
    {
        var item = await _context.ServiceCategories.FindAsync(id)
            ?? throw new KeyNotFoundException("Service category not found.");
        item.Name = request.Name;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("service-categories/{id}")]
    public async Task<IActionResult> DeleteServiceCategory(Guid id)
    {
        var item = await _context.ServiceCategories.FindAsync(id)
            ?? throw new KeyNotFoundException("Service category not found.");

        if (await _context.Services.AnyAsync(s => s.CategoryId == id))
            throw new InvalidOperationException("Cannot delete category with existing services.");

        _context.ServiceCategories.Remove(item);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Services ──

    [HttpPost("services")]
    public async Task<IActionResult> CreateService([FromBody] ServiceRequest request)
    {
        if (!await _context.ServiceCategories.AnyAsync(c => c.Id == request.CategoryId))
            throw new KeyNotFoundException("Service category not found.");

        if (await _context.Services.AnyAsync(s => s.CategoryId == request.CategoryId && s.Name == request.Name))
            throw new InvalidOperationException("Service already exists in this category.");

        var item = new Service { CategoryId = request.CategoryId, Name = request.Name, Description = request.Description, IsActive = true };
        _context.Services.Add(item);
        await _context.SaveChangesAsync();
        return Ok(new { item.Id, item.CategoryId, item.Name, item.Description });
    }

    [HttpPut("services/{id}")]
    public async Task<IActionResult> UpdateService(Guid id, [FromBody] ServiceRequest request)
    {
        var item = await _context.Services.FindAsync(id)
            ?? throw new KeyNotFoundException("Service not found.");
        item.Name = request.Name;
        item.Description = request.Description;
        if (request.CategoryId != Guid.Empty) item.CategoryId = request.CategoryId;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("services/{id}")]
    public async Task<IActionResult> DeleteService(Guid id)
    {
        var item = await _context.Services.FindAsync(id)
            ?? throw new KeyNotFoundException("Service not found.");

        if (await _context.WorkshopServices.AnyAsync(ws => ws.ServiceId == id))
            throw new InvalidOperationException("Cannot delete service used by workshops.");

        _context.Services.Remove(item);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    // ── Lookup Administration: Reminder Types ──

    [HttpPost("reminder-types")]
    public async Task<IActionResult> CreateReminderType([FromBody] LookupRequest request)
    {
        if (await _context.ReminderTypes.AnyAsync(r => r.Name == request.Name))
            throw new InvalidOperationException("Reminder type already exists.");

        var item = new ReminderType { Name = request.Name };
        _context.ReminderTypes.Add(item);
        await _context.SaveChangesAsync();
        return Ok(new { item.Id, item.Name });
    }

    [HttpPut("reminder-types/{id}")]
    public async Task<IActionResult> UpdateReminderType(Guid id, [FromBody] LookupRequest request)
    {
        var item = await _context.ReminderTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Reminder type not found.");
        item.Name = request.Name;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpDelete("reminder-types/{id}")]
    public async Task<IActionResult> DeleteReminderType(Guid id)
    {
        var item = await _context.ReminderTypes.FindAsync(id)
            ?? throw new KeyNotFoundException("Reminder type not found.");
        _context.ReminderTypes.Remove(item);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}

public class LookupRequest
{
    public string Name { get; set; } = string.Empty;
}

public class ServiceRequest
{
    public Guid CategoryId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
}

public class BroadcastRequest
{
    public string Type { get; set; } = "SYSTEM";
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
}
