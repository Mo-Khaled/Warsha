namespace Warsha.API.Application.Interfaces;

public interface IAiService
{
    Task<AiAskResult> AskAsync(AiAskContext context, CancellationToken ct = default);
}

/// <summary>A single prior turn in the conversation, oldest first.</summary>
public record AiTurn(bool IsUser, string Text);

public record AiVehicleContext(
    Guid BrandId,
    Guid ModelId,
    string BrandName,
    string BrandNameAr,
    string ModelName,
    string ModelNameAr,
    int Year,
    int Mileage
);

public record AiAskContext(
    string Question,
    string? VehicleContext,
    AiVehicleContext? Vehicle,
    string? HistoryDigest,
    IReadOnlyList<AiTurn> PriorTurns,
    string? UiLanguage
);

/// <summary>
/// The assistant's reply plus whatever usage/cost figures the provider
/// reported for this call — null when the provider doesn't report them.
/// </summary>
public record AiSource(string Title, string Url);

public record AiAskResult(
    string Text,
    int? TotalTokens,
    decimal? CostUsd,
    IReadOnlyList<AiSource> Sources
);
