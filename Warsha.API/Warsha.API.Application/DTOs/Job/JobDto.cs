namespace Warsha.API.Application.DTOs.Job;

public class JobDto
{
    public Guid Id { get; set; }
    public Guid BookingId { get; set; }
    public Guid? VehicleId { get; set; }
    public string? VehicleInfo { get; set; }
    public Guid CustomerId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public Guid WorkshopId { get; set; }
    public string Status { get; set; } = string.Empty;
    public DateTime? StartedAt { get; set; }
    public DateTime? CompletedAt { get; set; }
    public decimal? FinalPriceEgp { get; set; }
    public string? ServiceName { get; set; }
    public string? WorkshopName { get; set; }
    public List<JobNoteDto> Notes { get; set; } = new();
    public List<string> Photos { get; set; } = new();
    public DateTime CreatedAt { get; set; }
}

public class JobNoteDto
{
    public Guid Id { get; set; }
    public string Content { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}
