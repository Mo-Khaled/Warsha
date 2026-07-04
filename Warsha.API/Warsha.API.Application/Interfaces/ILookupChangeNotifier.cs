using Warsha.API.Application.DTOs.Lookup;

namespace Warsha.API.Application.Interfaces;

public interface ILookupChangeNotifier
{
    Task NotifyLookupChangedAsync(LookupChangedEvent change, CancellationToken cancellationToken = default);
}
