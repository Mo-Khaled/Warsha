namespace Warsha.API.Application.Interfaces;

/// <summary>
/// Resolves which vehicle brands are relevant to the current caller for
/// workshop/promotion visibility filtering. A null result means "no
/// filtering should be applied" — either because the caller isn't a
/// customer, or the customer doesn't own any vehicles yet.
/// </summary>
public interface ICustomerVehicleBrandService
{
    Task<List<Guid>?> GetVisibleBrandIdsAsync();
}
