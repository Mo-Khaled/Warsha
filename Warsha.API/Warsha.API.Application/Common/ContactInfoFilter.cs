using System.Text;
using System.Text.RegularExpressions;
using Warsha.API.Application.Exceptions;

namespace Warsha.API.Application.Common;

/// <summary>
/// Keeps contact details out of text a workshop writes for customers (job
/// notes, review replies, promotions, the workshop's name, description and
/// landmarks), so customer and workshop keep talking — and booking — through
/// Warsha instead of moving to a phone call or WhatsApp after the first visit.
/// A phone number is any run of 8+ digits (Western, Arabic-Indic or Persian),
/// allowing spaces, dashes, dots, slashes or brackets between them; prices,
/// mileages and years stay well below that.
/// </summary>
public static partial class ContactInfoFilter
{
    public const string Message =
        "Phone numbers and messaging links aren't allowed here. Customers reach you through Warsha.";

    private const int MinPhoneDigits = 8;

    [GeneratedRegex(@"\+?\d(?:[\s\-./()]{0,2}\d){7,}")]
    private static partial Regex DigitRun();

    [GeneratedRegex(@"(wa\.me|whatsapp\.com|chat\.whatsapp|t\.me/|telegram\.me|viber://|tel:)", RegexOptions.IgnoreCase)]
    private static partial Regex MessagingLink();

    public static bool ContainsContactInfo(string? text)
    {
        if (string.IsNullOrWhiteSpace(text)) return false;
        var normalized = NormalizeDigits(text);
        if (MessagingLink().IsMatch(normalized)) return true;
        foreach (Match m in DigitRun().Matches(normalized))
        {
            if (m.Value.Count(char.IsAsciiDigit) >= MinPhoneDigits) return true;
        }
        return false;
    }

    /// <summary>Throws a 400 CONTACT_INFO_NOT_ALLOWED if any of the texts holds a phone number or messaging link.</summary>
    public static void EnsureNone(params string?[] texts)
    {
        if (texts.Any(ContainsContactInfo))
            throw new ApiException(400, ApiErrorCodes.ContactInfoNotAllowed, Message);
    }

    private static string NormalizeDigits(string text)
    {
        var sb = new StringBuilder(text.Length);
        foreach (var c in text)
        {
            if (c is >= '٠' and <= '٩') sb.Append((char)('0' + (c - '٠')));
            else if (c is >= '۰' and <= '۹') sb.Append((char)('0' + (c - '۰')));
            else sb.Append(c);
        }
        return sb.ToString();
    }
}
