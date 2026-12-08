using Warsha.API.Application.Exceptions;

namespace Warsha.API.Application.Common;

/// <summary>
/// The location link a workshop or branch gives must open a map. Customers
/// tap it from "Directions", so anything else (a wa.me chat, a website with a
/// phone number) would be a way around Warsha.
/// </summary>
public static class MapsLinkRule
{
    public const string Message = "The location link must be a Google Maps, Apple Maps or Waze link.";

    public static bool IsAllowed(string? url)
    {
        if (string.IsNullOrWhiteSpace(url)) return true;
        if (!Uri.TryCreate(url.Trim(), UriKind.Absolute, out var uri)) return false;
        if (uri.Scheme != Uri.UriSchemeHttps && uri.Scheme != Uri.UriSchemeHttp) return false;
        if (!string.IsNullOrEmpty(uri.UserInfo)) return false;

        var host = uri.Host.ToLowerInvariant();
        var path = uri.AbsolutePath.ToLowerInvariant();

        if (host == "maps.app.goo.gl" || host == "maps.apple.com") return true;
        if (host == "goo.gl" && path.StartsWith("/maps")) return true;
        if (host == "waze.com" || host == "www.waze.com" || host == "ul.waze.com") return true;

        // maps.google.com, maps.google.com.eg, google.com/maps, www.google.com.eg/maps, ...
        var labels = host.Split('.');
        var googleAt = Array.IndexOf(labels, "google");
        if (googleAt < 0 || !IsGoogleTld(labels[(googleAt + 1)..])) return false;
        var sub = string.Join('.', labels[..googleAt]);
        if (sub == "maps") return true;
        return (sub == "" || sub == "www") && (path == "/maps" || path.StartsWith("/maps/"));
    }

    /// <summary>Throws a 400 MAPS_LINK_INVALID unless the link is empty or opens a map.</summary>
    public static void Ensure(string? url)
    {
        if (!IsAllowed(url))
            throw new ApiException(400, ApiErrorCodes.MapsLinkInvalid, Message);
    }

    private static bool IsGoogleTld(string[] rest) => rest.Length switch
    {
        1 => rest[0].Length is 2 or 3,
        2 => rest[0] is "com" or "co" && rest[1].Length == 2,
        _ => false,
    };
}
