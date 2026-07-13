using System.Text;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ExportController : ControllerBase
{
    private static string SanitizeCsv(string? value)
    {
        if (string.IsNullOrEmpty(value)) return "";
        // Strip leading whitespace/newlines that can hide a formula prefix
        var trimmed = value.TrimStart('\n', '\r', '\t', ' ');
        var escaped = value.Replace("\"", "\"\"");
        return "=+-@\t\r".Contains(trimmed.Length > 0 ? trimmed[0] : '\0')
            ? "'" + escaped
            : escaped;
    }

    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IFeatureGateService _featureGate;

    public ExportController(WarshaDbContext context, ICurrentUserService currentUser, IFeatureGateService featureGate)
    {
        _context = context;
        _currentUser = currentUser;
        _featureGate = featureGate;
    }

    [HttpGet("vehicles/{vehicleId}/history")]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<IActionResult> ExportVehicleHistory(Guid vehicleId)
    {
        if (!await _featureGate.CanExportDataAsync(_currentUser.UserId))
            throw new InvalidOperationException("Data export is a premium feature. Upgrade your plan.");

        var vehicle = await _context.Vehicles
            .Include(v => v.Brand).Include(v => v.Model)
            .FirstOrDefaultAsync(v => v.Id == vehicleId && v.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Vehicle not found.");

        var bookings = await _context.Bookings
            .Include(b => b.Workshop).Include(b => b.Service)
            .Where(b => b.VehicleId == vehicleId)
            .OrderByDescending(b => b.BookingDate)
            .ToListAsync();

        var csv = new StringBuilder();
        csv.AppendLine($"Service History for {vehicle.Brand.Name} {vehicle.Model.Name} ({vehicle.Year})");
        csv.AppendLine("Date,Time,Workshop,Service,Status,Notes");

        foreach (var b in bookings)
        {
            csv.AppendLine($"{b.BookingDate},{b.BookingTime},\"{SanitizeCsv(b.Workshop.Name)}\",\"{SanitizeCsv(b.Service.Name)}\",{b.Status},\"{SanitizeCsv(b.Notes)}\"");
        }

        return File(Encoding.UTF8.GetBytes(csv.ToString()), "text/csv", $"vehicle-history-{vehicleId}.csv");
    }

    [HttpGet("bookings")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> ExportBookings()
    {
        if (!await _featureGate.CanExportDataAsync(_currentUser.UserId))
            throw new InvalidOperationException("Data export is a premium feature. Upgrade your plan.");

        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var bookings = await _context.Bookings
            .Include(b => b.Customer).Include(b => b.Vehicle).ThenInclude(v => v!.Brand)
            .Include(b => b.Vehicle).ThenInclude(v => v!.Model).Include(b => b.Service)
            .Where(b => b.WorkshopId == workshop.Id)
            .OrderByDescending(b => b.BookingDate)
            .ToListAsync();

        var csv = new StringBuilder();
        csv.AppendLine("Date,Time,Customer,Vehicle,Service,Status,Notes");

        foreach (var b in bookings)
        {
            var vehicleText = b.Vehicle != null
                ? $"{b.Vehicle.Brand.Name} {b.Vehicle.Model.Name}"
                : b.VehicleInfoSnapshot ?? "";
            csv.AppendLine($"{b.BookingDate},{b.BookingTime},\"{SanitizeCsv(b.Customer.FullName)}\",\"{SanitizeCsv(vehicleText)}\",\"{SanitizeCsv(b.Service.Name)}\",{b.Status},\"{SanitizeCsv(b.Notes)}\"");
        }

        return File(Encoding.UTF8.GetBytes(csv.ToString()), "text/csv", "bookings-export.csv");
    }

    [HttpGet("jobs")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> ExportJobs()
    {
        if (!await _featureGate.CanExportDataAsync(_currentUser.UserId))
            throw new InvalidOperationException("Data export is a premium feature. Upgrade your plan.");

        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var jobs = await _context.Jobs
            .Include(j => j.Customer).Include(j => j.Vehicle).ThenInclude(v => v!.Brand)
            .Include(j => j.Vehicle).ThenInclude(v => v!.Model)
            .Include(j => j.Booking)
            .Where(j => j.WorkshopId == workshop.Id)
            .OrderByDescending(j => j.CreatedAt)
            .ToListAsync();

        var csv = new StringBuilder();
        csv.AppendLine("Started,Completed,Customer,Vehicle,Status");

        foreach (var j in jobs)
        {
            var vehicleText = j.Vehicle != null
                ? $"{j.Vehicle.Brand.Name} {j.Vehicle.Model.Name}"
                : j.Booking.VehicleInfoSnapshot ?? "";
            csv.AppendLine($"{j.StartedAt},{j.CompletedAt},\"{SanitizeCsv(j.Customer.FullName)}\",\"{SanitizeCsv(vehicleText)}\",{j.Status}");
        }

        return File(Encoding.UTF8.GetBytes(csv.ToString()), "text/csv", "jobs-export.csv");
    }

    [HttpGet("reviews")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> ExportReviews()
    {
        if (!await _featureGate.CanExportDataAsync(_currentUser.UserId))
            throw new InvalidOperationException("Data export is a premium feature. Upgrade your plan.");

        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var reviews = await _context.Reviews
            .Include(r => r.Customer).Include(r => r.Reply)
            .Where(r => r.WorkshopId == workshop.Id)
            .OrderByDescending(r => r.CreatedAt)
            .ToListAsync();

        var csv = new StringBuilder();
        csv.AppendLine("Date,Customer,Rating,Comment,Reply");

        foreach (var r in reviews)
        {
            csv.AppendLine($"{r.CreatedAt:yyyy-MM-dd},\"{SanitizeCsv(r.Customer.FullName)}\",{r.Rating},\"{SanitizeCsv(r.Comment)}\",\"{SanitizeCsv(r.Reply?.Content)}\"");
        }

        return File(Encoding.UTF8.GetBytes(csv.ToString()), "text/csv", "reviews-export.csv");
    }
}
