using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Booking;

public class CreateBookingRequest
{
    [Required]
    public Guid VehicleId { get; set; }

    [Required]
    public Guid WorkshopId { get; set; }

    [Required]
    public Guid ServiceId { get; set; }

    [Required, RegularExpression(@"^\d{4}-\d{2}-\d{2}$", ErrorMessage = "Date must be in yyyy-MM-dd format.")]
    public string BookingDate { get; set; } = string.Empty;

    [Required, RegularExpression(@"^\d{2}:\d{2}$", ErrorMessage = "Time must be in HH:mm format.")]
    public string BookingTime { get; set; } = string.Empty;

    [StringLength(1000)]
    public string? Notes { get; set; }
}
