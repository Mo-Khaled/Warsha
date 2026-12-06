using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class Job : BaseEntity
{
    public Guid BookingId { get; set; }
    public Guid? VehicleId { get; set; }
    public Guid CustomerId { get; set; }
    public Guid WorkshopId { get; set; }
    public JobStatus Status { get; set; } = JobStatus.WAITING;
    public DateTime? StartedAt { get; set; }
    public DateTime? CompletedAt { get; set; }
    /// <summary>What the customer paid, entered by the workshop when it completes the job (the invoice).</summary>
    public decimal? FinalPriceEgp { get; set; }

    public Booking Booking { get; set; } = null!;
    public Vehicle? Vehicle { get; set; }
    public User Customer { get; set; } = null!;
    public Workshop Workshop { get; set; } = null!;
    public ICollection<JobNote> Notes { get; set; } = new List<JobNote>();
    public ICollection<JobPhoto> Photos { get; set; } = new List<JobPhoto>();
}
