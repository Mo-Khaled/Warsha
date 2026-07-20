namespace Warsha.API.Application.Interfaces;

public interface IAiService
{
    Task<AiAskResult> AskAsync(AiAskContext context, CancellationToken ct = default);
}

/// <summary>A single prior turn in the conversation, oldest first.</summary>
public record AiTurn(bool IsUser, string Text);

public record AiAskContext(
    string Question,
    string? VehicleContext,
    string? HistoryDigest,
    IReadOnlyList<AiTurn> PriorTurns
);

/// <summary>
/// The assistant's reply plus whatever usage/cost figures the provider
/// reported for this call — null when the provider doesn't report them.
/// </summary>
public record AiAskResult(string Text, int? TotalTokens, decimal? CostUsd);
