using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Common;
using Warsha.API.Application.DTOs.Booking;
using Warsha.API.Application.Exceptions;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class BookingController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IFeatureGateService _featureGate;

    public BookingController(WarshaDbContext context, ICurrentUserService currentUser, IFeatureGateService featureGate)
    {
        _context = context;
        _currentUser = currentUser;
        _featureGate = featureGate;
    }

    [HttpPost]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<ActionResult<BookingDto>> Create([FromBody] CreateBookingRequest request)
    {
        var vehicle = await _context.Vehicles
            .Include(v => v.Brand).Include(v => v.Model)
            .FirstOrDefaultAsync(v => v.Id == request.VehicleId)
            ?? throw new InvalidOperationException("Vehicle not found.");
        if (vehicle.OwnerId != _currentUser.UserId)
            throw new InvalidOperationException("Vehicle does not belong to you.");

        var workshop = await _context.Workshops.FindAsync(request.WorkshopId)
            ?? throw new InvalidOperationException("Workshop not found.");
        if (workshop.ApprovalStatus != ApprovalStatus.APPROVED || !workshop.IsActive)
            throw new InvalidOperationException("Workshop is not available for booking.");

        var workshopHasService = await _context.WorkshopServices
            .AnyAsync(ws => ws.WorkshopId == request.WorkshopId && ws.ServiceId == request.ServiceId);
        if (!workshopHasService)
            throw new ApiException(400, ApiErrorCodes.ServiceNotOffered, "This workshop doesn't offer that service.");

        var hours = await _context.WorkshopWorkingHours
            .Where(h => h.WorkshopId == request.WorkshopId)
            .ToListAsync();
        var (bookingDate, bookingTime) = BookingTimeRules.Validate(request.BookingDate, request.BookingTime, hours, DateTime.UtcNow);

        var booking = new Booking
        {
            CustomerId = _currentUser.UserId,
            VehicleId = request.VehicleId,
            WorkshopId = request.WorkshopId,
            ServiceId = request.ServiceId,
            BookingDate = bookingDate,
            BookingTime = bookingTime,
            Status = BookingStatus.PENDING,
            Notes = request.Notes,
            VehicleInfoSnapshot = $"{vehicle.Brand.Name} {vehicle.Model.Name} {vehicle.Year}"
        };

        _context.Bookings.Add(booking);
        await _context.SaveChangesAsync();
        return Ok(await GetBookingDto(booking.Id));
    }

    [HttpGet("my")]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<ActionResult<List<BookingDto>>> MyBookings()
    {
        var bookings = await BookingQuery()
            .Where(b => b.CustomerId == _currentUser.UserId)
            .ToListAsync();
        return Ok(bookings);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<BookingDto>> GetBooking(Guid id)
    {
        var booking = await GetBookingDto(id);
        if (booking.CustomerId != _currentUser.UserId)
        {
            var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId);
            if (workshop == null || booking.WorkshopId != workshop.Id)
                throw new UnauthorizedAccessException("Access denied.");
        }
        return Ok(booking);
    }

    [HttpPost("{id}/cancel")]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<IActionResult> Cancel(Guid id)
    {
        var booking = await _context.Bookings.FindAsync(id)
            ?? throw new KeyNotFoundException("Booking not found.");
        if (booking.CustomerId != _currentUser.UserId)
            throw new UnauthorizedAccessException("Access denied.");
        if (booking.Status == BookingStatus.COMPLETED)
            throw new InvalidOperationException("Cannot cancel a completed booking.");

        booking.Status = BookingStatus.CANCELLED;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpGet("workshop/requests")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<List<BookingDto>>> WorkshopBookingRequests()
    {
        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var bookings = await BookingQuery()
            .Where(b => b.WorkshopId == workshop.Id)
            .ToListAsync();
        return Ok(bookings);
    }

    [HttpPost("{id}/confirm")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> Confirm(Guid id)
    {
        if (!await _featureGate.CanAcceptBookingAsync(_currentUser.UserId))
            throw new InvalidOperationException("Active booking limit reached. Upgrade to Premium for unlimited bookings.");

        var booking = await GetBookingForWorkshopOwner(id);
        if (booking.Status != BookingStatus.PENDING)
            throw new InvalidOperationException("Only pending bookings can be confirmed.");

        booking.Status = BookingStatus.CONFIRMED;

        var job = new Job
        {
            BookingId = booking.Id,
            VehicleId = booking.VehicleId,
            CustomerId = booking.CustomerId,
            WorkshopId = booking.WorkshopId,
            Status = JobStatus.WAITING
        };
        _context.Jobs.Add(job);

        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("{id}/reject")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> Reject(Guid id)
    {
        var booking = await GetBookingForWorkshopOwner(id);
        if (booking.Status != BookingStatus.PENDING)
            throw new InvalidOperationException("Only pending bookings can be rejected.");

        booking.Status = BookingStatus.REJECTED;
        await _context.SaveChangesAsync();
        return NoContent();
    }

    private async Task<Booking> GetBookingForWorkshopOwner(Guid bookingId)
    {
        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var booking = await _context.Bookings.FindAsync(bookingId)
            ?? throw new KeyNotFoundException("Booking not found.");

        if (booking.WorkshopId != workshop.Id)
            throw new UnauthorizedAccessException("Access denied.");

        return booking;
    }

    // Vehicle carries a global query filter scoping it to its owner
    // (_currentUserId == v.OwnerId), but bookings must be visible to both
    // the customer who booked and the workshop owner reviewing requests —
    // neither of whom is guaranteed to be the vehicle's owner in the latter
    // case. Access to a booking itself is already checked explicitly by each
    // action, so bypass the filter here rather than have the workshop
    // owner's requests silently come back empty.
    private IQueryable<BookingDto> BookingQuery() => _context.Bookings
        .IgnoreQueryFilters()
        .Include(b => b.Customer).Include(b => b.Vehicle).ThenInclude(v => v!.Brand)
        .Include(b => b.Vehicle).ThenInclude(v => v!.Model)
        .Include(b => b.Workshop).Include(b => b.Service)
        .OrderByDescending(b => b.CreatedAt)
        .Select(b => new BookingDto
        {
            Id = b.Id, CustomerId = b.CustomerId, CustomerName = b.Customer.FullName,
            VehicleId = b.VehicleId,
            VehicleInfo = b.Vehicle != null
                ? b.Vehicle.Brand.Name + " " + b.Vehicle.Model.Name + " " + b.Vehicle.Year
                : b.VehicleInfoSnapshot,
            WorkshopId = b.WorkshopId, WorkshopName = b.Workshop.Name,
            ServiceId = b.ServiceId, ServiceName = b.Service.Name,
            BookingDate = b.BookingDate.ToString("yyyy-MM-dd"),
            BookingTime = b.BookingTime.ToString("HH:mm"),
            Status = b.Status.ToString(), Notes = b.Notes, CreatedAt = b.CreatedAt
        });

    private async Task<BookingDto> GetBookingDto(Guid id) =>
        await BookingQuery().FirstOrDefaultAsync(b => b.Id == id)
        ?? throw new KeyNotFoundException("Booking not found.");
}
