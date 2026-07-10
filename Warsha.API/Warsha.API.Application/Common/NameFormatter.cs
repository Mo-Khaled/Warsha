namespace Warsha.API.Application.Common;

public static class NameFormatter
{
    public static string CapitalizeWords(string name)
    {
        var words = name.Trim().Split(' ', StringSplitOptions.RemoveEmptyEntries);
        for (var i = 0; i < words.Length; i++)
        {
            var word = words[i];
            words[i] = char.ToUpperInvariant(word[0]) + word[1..].ToLowerInvariant();
        }
        return string.Join(' ', words);
    }
}
