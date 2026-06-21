using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Workshop;

public class CreateWorkshopRequest
{
    [Required, StringLength(200, MinimumLength = 2)]
    public string Name { get; set; } = string.Empty;

    [StringLength(2000)]
    public string? Description { get; set; }

    [StringLength(20), Phone]
    public string? Phone { get; set; }

    [StringLength(500)]
    public string? Address { get; set; }

    [Range(-90, 90)]
    public double? Latitude { get; set; }

    [Range(-180, 180)]
    public double? Longitude { get; set; }

    [Required, MinLength(1)]
    public List<Guid> ServiceIds { get; set; } = new();
}
