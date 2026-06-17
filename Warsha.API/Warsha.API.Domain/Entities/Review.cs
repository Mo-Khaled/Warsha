using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class Review : BaseEntity
{
    public Guid BookingId { get; set; }
    public Guid CustomerId { get; set; }
    public Guid WorkshopId { get; set; }
    public int Rating { get; set; }
    public string? Comment { get; set; }

    public Booking Booking { get; set; } = null!;
    public User Customer { get; set; } = null!;
    public Workshop Workshop { get; set; } = null!;
    public ReviewReply? Reply { get; set; }
}
