namespace Warsha.API.Application.DTOs.Workshop;

/// <summary>
/// JSON envelope used purely as the old/new payload for the "Location" field
/// in WorkshopPendingUpdate, mirroring how WorkshopBrandsUpdateDto is used
/// for the "Brands" field's pending-update payload.
/// </summary>
public class WorkshopLocationUpdateDto
{
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
}
