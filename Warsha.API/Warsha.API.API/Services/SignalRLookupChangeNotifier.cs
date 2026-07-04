using Microsoft.AspNetCore.SignalR;
using Warsha.API.API.Hubs;
using Warsha.API.Application.DTOs.Lookup;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.API.Services;

public class SignalRLookupChangeNotifier : ILookupChangeNotifier
{
    private readonly IHubContext<LookupHub> _hubContext;

    public SignalRLookupChangeNotifier(IHubContext<LookupHub> hubContext)
    {
        _hubContext = hubContext;
    }

    public Task NotifyLookupChangedAsync(
        LookupChangedEvent change,
        CancellationToken cancellationToken = default)
    {
        return _hubContext.Clients.All.SendAsync("LookupChanged", change, cancellationToken);
    }
}
