using Google.Apis.Auth;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

/// <summary>
/// Verifies Google Sign-In ID tokens. The accepted audiences come from
/// GoogleAuth:ClientIds (comma-separated; env GoogleAuth__ClientIds): the
/// OAuth client IDs of the apps that may sign in — the web client ID the
/// mobile app requests tokens for, plus the iOS/Android ones if used directly.
/// </summary>
public class GoogleTokenValidator : IGoogleTokenValidator
{
    private readonly string[] _clientIds;
    private readonly ILogger<GoogleTokenValidator> _logger;

    public GoogleTokenValidator(IConfiguration configuration, ILogger<GoogleTokenValidator> logger)
    {
        _clientIds = (configuration["GoogleAuth:ClientIds"] ?? string.Empty)
            .Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        _logger = logger;
    }

    public bool IsConfigured => _clientIds.Length > 0;

    public async Task<GoogleIdentity?> ValidateAsync(string idToken)
    {
        if (!IsConfigured)
            return null;

        try
        {
            var payload = await GoogleJsonWebSignature.ValidateAsync(idToken, new GoogleJsonWebSignature.ValidationSettings
            {
                Audience = _clientIds
            });
            return new GoogleIdentity(payload.Subject, payload.Email, payload.EmailVerified, payload.Name, payload.Picture);
        }
        catch (InvalidJwtException ex)
        {
            _logger.LogInformation("Rejected Google ID token: {Reason}", ex.Message);
            return null;
        }
    }
}
