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

/// <summary>
/// Single source of truth for what counts as a safe, presentable AI source —
/// used both when parsing a provider response and again before persisting it,
/// so the two layers can't silently drift apart.
/// </summary>
public static class AiSourceSanitizer
{
    private const int MaxTitleLength = 300;
    private const int MaxUrlLength = 2048;
    private const int MaxSources = 3;

    public static IReadOnlyList<AiSource> Sanitize(IEnumerable<AiSource> sources)
    {
        var seenUrls = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        return sources
            .Where(source =>
                source.Title.Length is > 0 and <= MaxTitleLength
                && source.Url.Length <= MaxUrlLength
                && Uri.TryCreate(source.Url, UriKind.Absolute, out var uri)
                && uri.Scheme == Uri.UriSchemeHttps
                && seenUrls.Add(uri.AbsoluteUri))
            .Take(MaxSources)
            .ToList();
    }
}
