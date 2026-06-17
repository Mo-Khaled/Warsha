namespace Warsha.API.Application.DTOs.Booking;

public class BookingDto
{
    public Guid Id { get; set; }
    public Guid CustomerId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public Guid VehicleId { get; set; }
    public string VehicleInfo { get; set; } = string.Empty;
    public Guid WorkshopId { get; set; }
    public string WorkshopName { get; set; } = string.Empty;
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public string BookingDate { get; set; } = string.Empty;
    public string BookingTime { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public string? Notes { get; set; }
    public DateTime CreatedAt { get; set; }
}
