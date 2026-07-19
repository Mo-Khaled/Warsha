namespace Warsha.API.Application.Interfaces;

public interface IAiService
{
    Task<string> AskAsync(AiAskContext context, CancellationToken ct = default);
}

/// <summary>A single prior turn in the conversation, oldest first.</summary>
public record AiTurn(bool IsUser, string Text);

public record AiAskContext(
    string Question,
    string? VehicleContext,
    string? HistoryDigest,
    IReadOnlyList<AiTurn> PriorTurns
);
