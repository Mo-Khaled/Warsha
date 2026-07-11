namespace Warsha.API.Application.DTOs.Workshop;

/// <summary>
/// JSON envelope used purely as the old/new payload for the "Brands" field
/// in WorkshopPendingUpdate, mirroring how WorkshopPhoneNumberDto is used
/// for the "PhoneNumbers" field's pending-update payload.
/// </summary>
public class WorkshopBrandsUpdateDto
{
    public bool ServesAllBrands { get; set; }
    public List<Guid> BrandIds { get; set; } = new();
}
