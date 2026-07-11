using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Workshop;

public class UpdateWorkshopRequest
{
    [StringLength(200, MinimumLength = 2)]
    public string? Name { get; set; }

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

    public List<WorkshopPhoneNumberRequest>? PhoneNumbers { get; set; }

    public List<Guid>? BrandIds { get; set; }
    public bool? ServesAllBrands { get; set; }
}
