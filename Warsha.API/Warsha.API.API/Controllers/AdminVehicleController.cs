using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin")]
[Authorize(Roles = "ADMIN")]
public class AdminVehicleController : ControllerBase
{
    private const long MaxVehiclePhotoBytes = 5 * 1024 * 1024;
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IVehiclePhotoService _vehiclePhotoService;

    public AdminVehicleController(WarshaDbContext context, ICurrentUserService currentUser, IVehiclePhotoService vehiclePhotoService)
    {
        _context = context;
        _currentUser = currentUser;
        _vehiclePhotoService = vehiclePhotoService;
    }

    [HttpGet("vehicles")]
    public async Task<IActionResult> ListVehicles(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        [FromQuery] string? search = null,
        [FromQuery] bool? hasPhoto = null,
        CancellationToken cancellationToken = default)
    {
        page = Math.Max(1, page);
        pageSize = Math.Clamp(pageSize, 1, 100);
        var query = _context.Vehicles.AsNoTracking()
            .Include(v => v.Owner).Include(v => v.Brand).Include(v => v.Model).AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            var pattern = $"%{search.Trim()}%";
            query = query.Where(v =>
                EF.Functions.ILike(v.Owner.FullName, pattern) ||
                EF.Functions.ILike(v.Owner.Email, pattern) ||
                EF.Functions.ILike(v.Brand.Name, pattern) ||
                EF.Functions.ILike(v.Model.Name, pattern) ||
                (v.PlateNumber != null && EF.Functions.ILike(v.PlateNumber, pattern)));
        }
        if (hasPhoto.HasValue)
            query = query.Where(v => (v.ImageUrl != null) == hasPhoto.Value);

        var total = await query.CountAsync(cancellationToken);
        Response.Headers["X-Total-Count"] = total.ToString();
        var vehicles = await query.OrderByDescending(v => v.CreatedAt)
            .Skip((page - 1) * pageSize).Take(pageSize)
            .Select(v => new
            {
                v.Id, OwnerId = v.OwnerId, OwnerName = v.Owner.FullName, OwnerEmail = v.Owner.Email,
                BrandName = v.Brand.Name, ModelName = v.Model.Name, v.Year, v.PlateNumber, v.ImageUrl, v.CreatedAt
            }).ToListAsync(cancellationToken);
        return Ok(vehicles);
    }

    [HttpPost("vehicles/{id}/photo")]
    [RequestSizeLimit(MaxVehiclePhotoBytes)]
    [Consumes("multipart/form-data")]
    public async Task<IActionResult> UploadPhoto(Guid id, [FromForm] VehiclePhotoUploadRequest request, CancellationToken cancellationToken)
    {
        if (request.File is null)
            throw new InvalidOperationException("A vehicle photo file is required.");

        await using var stream = request.File.OpenReadStream();
        await _vehiclePhotoService.UploadAsync(
            id, _currentUser.UserId, VehiclePhotoAccessScope.AnyVehicle,
            new VehiclePhotoUpload(request.File.FileName, request.File.Length, stream), cancellationToken);
        return NoContent();
    }

    [HttpDelete("vehicles/{id}/photo")]
    public async Task<IActionResult> DeletePhoto(Guid id, CancellationToken cancellationToken)
    {
        await _vehiclePhotoService.DeleteAsync(id, _currentUser.UserId, VehiclePhotoAccessScope.AnyVehicle, cancellationToken);
        return NoContent();
    }
}
