using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Workshop;

public class CreateWorkshopRequest
{
    [Required, StringLength(200, MinimumLength = 2)]
    public string Name { get; set; } = string.Empty;

    [StringLength(2000)]
    public string? Description { get; set; }

    [StringLength(100)]
    public string? City { get; set; }

    [StringLength(200)]
    public string? Street { get; set; }

    [StringLength(20)]
    public string? PostalCode { get; set; }

    [StringLength(200)]
    public string? Landmark { get; set; }

    [StringLength(500)]
    public string? MapsUrl { get; set; }

    [Range(-90, 90)]
    public double? Latitude { get; set; }

    [Range(-180, 180)]
    public double? Longitude { get; set; }

    [Required, MinLength(1)]
    public List<Guid> ServiceIds { get; set; } = new();

    [Required, MinLength(1)]
    public List<WorkshopPhoneNumberRequest> PhoneNumbers { get; set; } = new();

    // BrandIds is not [Required, MinLength(1)] because the real invariant is
    // "at least one brand OR ServesAllBrands" — a cross-field rule enforced
    // in the controller, not expressible with a single attribute.
    public List<Guid> BrandIds { get; set; } = new();
    public bool ServesAllBrands { get; set; }
}
