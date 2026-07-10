namespace Warsha.API.Application.Interfaces;

public interface IAiService
{
    Task<string> AskAsync(string question, string? vehicleContext, CancellationToken ct = default);
}
