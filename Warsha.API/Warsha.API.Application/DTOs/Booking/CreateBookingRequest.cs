namespace Warsha.API.Application.DTOs.Booking;

public class CreateBookingRequest
{
    public Guid VehicleId { get; set; }
    public Guid WorkshopId { get; set; }
    public Guid ServiceId { get; set; }
    public string BookingDate { get; set; } = string.Empty;
    public string BookingTime { get; set; } = string.Empty;
    public string? Notes { get; set; }
}
