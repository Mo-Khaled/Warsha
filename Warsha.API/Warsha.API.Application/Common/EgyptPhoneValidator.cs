using System.Text.RegularExpressions;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Application.Common;

public static partial class EgyptPhoneValidator
{
    public static readonly string[] LandlineAreaCodes =
    [
        "02", "03", "040", "045", "048", "050", "055", "057", "060", "062",
        "064", "065", "066", "068", "082", "084", "086", "088", "092", "093",
        "095", "096", "097"
    ];

    public static bool IsValid(string number, PhoneNumberType type) => type switch
    {
        PhoneNumberType.MOBILE => MobileRegex().IsMatch(number),
        PhoneNumberType.LANDLINE => IsValidLandline(number),
        PhoneNumberType.HOTLINE => HotlineRegex().IsMatch(number),
        _ => false
    };

    private static bool IsValidLandline(string number)
    {
        if (!DigitsOnlyRegex().IsMatch(number)) return false;
        if (number.Length is < 9 or > 10) return false;

        var areaCode = LandlineAreaCodes
            .Where(number.StartsWith)
            .OrderByDescending(code => code.Length)
            .FirstOrDefault();

        return areaCode != null;
    }

    [GeneratedRegex(@"^01[0125]\d{8}$")]
    private static partial Regex MobileRegex();

    [GeneratedRegex(@"^19\d{1,4}$")]
    private static partial Regex HotlineRegex();

    [GeneratedRegex(@"^\d+$")]
    private static partial Regex DigitsOnlyRegex();
}
