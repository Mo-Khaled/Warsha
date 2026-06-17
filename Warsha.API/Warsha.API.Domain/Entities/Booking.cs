using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class Booking : BaseEntity
{
    public Guid CustomerId { get; set; }
    public Guid VehicleId { get; set; }
    public Guid WorkshopId { get; set; }
    public Guid ServiceId { get; set; }
    public DateOnly BookingDate { get; set; }
    public TimeOnly BookingTime { get; set; }
    public BookingStatus Status { get; set; } = BookingStatus.PENDING;
    public string? Notes { get; set; }

    public User Customer { get; set; } = null!;
    public Vehicle Vehicle { get; set; } = null!;
    public Workshop Workshop { get; set; } = null!;
    public Service Service { get; set; } = null!;
    public Job? Job { get; set; }
    public Review? Review { get; set; }
}
