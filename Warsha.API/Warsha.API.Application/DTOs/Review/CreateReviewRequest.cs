namespace Warsha.API.Application.DTOs.Review;

public class CreateReviewRequest
{
    public Guid BookingId { get; set; }
    public int Rating { get; set; }
    public string? Comment { get; set; }
}

public class CreateReviewReplyRequest
{
    public string Content { get; set; } = string.Empty;
}
