using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Review;

public class CreateReviewRequest
{
    [Required]
    public Guid BookingId { get; set; }

    [Required, Range(1, 5)]
    public int Rating { get; set; }

    [StringLength(2000)]
    public string? Comment { get; set; }
}

public class CreateReviewReplyRequest
{
    [Required, StringLength(2000, MinimumLength = 1)]
    public string Content { get; set; } = string.Empty;
}
