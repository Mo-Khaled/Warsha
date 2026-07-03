namespace Warsha.API.Application.DTOs.Review;

public class ReviewDto
{
    public Guid Id { get; set; }
    public Guid BookingId { get; set; }
    public Guid CustomerId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public Guid WorkshopId { get; set; }
    public string WorkshopName { get; set; } = string.Empty;
    public int Rating { get; set; }
    public string? Comment { get; set; }
    public ReviewReplyDto? Reply { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class ReviewReplyDto
{
    public Guid Id { get; set; }
    public string Content { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}
