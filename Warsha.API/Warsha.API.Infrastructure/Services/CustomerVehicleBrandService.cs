using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Infrastructure.Services;

public class CustomerVehicleBrandService : ICustomerVehicleBrandService
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public CustomerVehicleBrandService(WarshaDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<List<Guid>?> GetVisibleBrandIdsAsync()
    {
        if (_currentUser.Role != "CUSTOMER") return null;

        var brandIds = await _context.Vehicles
            .Where(v => v.OwnerId == _currentUser.UserId)
            .Select(v => v.BrandId)
            .Distinct()
            .ToListAsync();

        return brandIds.Count == 0 ? null : brandIds;
    }
}
