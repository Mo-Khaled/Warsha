using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Announcement;

public class AnnouncementRequest
{
    [Required]
    public string Type { get; set; } = string.Empty;

    [Required, StringLength(200, MinimumLength = 1)]
    public string Title { get; set; } = string.Empty;

    [Required, StringLength(1000, MinimumLength = 1)]
    public string Body { get; set; } = string.Empty;

    [StringLength(200)]
    public string? WorkshopName { get; set; }

    public DateTime? ValidUntil { get; set; }
    public bool IsActive { get; set; } = true;
    public int DisplayOrder { get; set; }
}
