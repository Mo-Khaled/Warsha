namespace Warsha.API.Application.Interfaces;

/// <summary>The Google account a verified ID token belongs to.</summary>
public sealed record GoogleIdentity(string Subject, string Email, bool EmailVerified, string? Name, string? Picture);

public interface IGoogleTokenValidator
{
    /// <summary>False when no Google client IDs are configured.</summary>
    bool IsConfigured { get; }

    /// <summary>
    /// Checks the token's signature, issuer, expiry and audience (one of our
    /// client IDs). Returns null when the token is not valid.
    /// </summary>
    Task<GoogleIdentity?> ValidateAsync(string idToken);
}
