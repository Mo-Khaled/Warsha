using Warsha.API.Domain.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Infrastructure.Repositories;

public class UnitOfWork : IUnitOfWork
{
    private readonly WarshaDbContext _context;

    public UnitOfWork(WarshaDbContext context)
    {
        _context = context;
    }

    public async Task<int> SaveChangesAsync() => await _context.SaveChangesAsync();

    public void Dispose() => _context.Dispose();
}
