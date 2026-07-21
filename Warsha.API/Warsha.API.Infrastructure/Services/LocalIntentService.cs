using System.Text.RegularExpressions;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.Infrastructure.Services;

/// <summary>
/// Recognizes context-independent chit-chat (greeting/thanks/goodbye) so it
/// can be answered instantly without calling the AI provider. Deliberately
/// does NOT intercept bare confirmations ("yes"/"no"/"ok") — their correct
/// handling depends on what the assistant just asked, so they always need
/// to reach the model.
/// </summary>
public class LocalIntentService : ILocalIntentService
{
    private static readonly Regex Greeting = new(
        @"^(hi+|hello+|hey+|good\s?(morning|afternoon|evening)|مرحبا|السلام عليكم|اهلا|أهلا)[\s!.?]*$",
        RegexOptions.IgnoreCase | RegexOptions.Compiled);

    private static readonly Regex Thanks = new(
        @"^(thanks?( you)?|thank\s?u|ty|شكرا|تشكرات|يعطيك العافية)[\s!.?]*$",
        RegexOptions.IgnoreCase | RegexOptions.Compiled);

    private static readonly Regex Goodbye = new(
        @"^(bye+|goodbye|see\s?you|take care|مع السلامة|باي)[\s!.?]*$",
        RegexOptions.IgnoreCase | RegexOptions.Compiled);

    // The correct answer never depends on conversation context, so — like
    // greeting/thanks/goodbye — it's safe to hardcode. This also sidesteps
    // the free-tier model occasionally failing on exactly this question.
    private static readonly Regex Identity = new(
        @"^(who\s?are\s?you|what\s?are\s?you|what'?s\s?your\s?name|من\s?انت|مين\s?انت|ايه\s?انت|اسمك\s?ايه)[\s!.?]*$",
        RegexOptions.IgnoreCase | RegexOptions.Compiled);

    private static readonly Regex ArabicChars = new(@"[؀-ۿ]", RegexOptions.Compiled);

    public string? DetectCannedReply(string question)
    {
        var trimmed = question.Trim();
        var isArabic = ArabicChars.IsMatch(trimmed);

        if (Greeting.IsMatch(trimmed))
            return isArabic ? "مرحباً! 👋 كيف يمكنني مساعدتك بخصوص سيارتك اليوم؟" : "Hi! 👋 How can I help with your vehicle today?";

        if (Thanks.IsMatch(trimmed))
            return isArabic ? "على الرحب والسعة! أخبرني إذا احتجت أي شيء آخر." : "You're welcome! Let me know if anything else comes up.";

        if (Goodbye.IsMatch(trimmed))
            return isArabic ? "أتمنى لك يوماً سعيداً! 🚗" : "Have a great day! 🚗";

        if (Identity.IsMatch(trimmed))
            return isArabic
                ? "أنا Warsha Mechanic، مساعدك الذكي لأسئلة السيارات داخل تطبيق Warsha. اسألني عن أي شيء يخص سيارتك!"
                : "I'm Warsha Mechanic, your AI assistant for vehicle questions inside the Warsha app. Ask me anything about your car!";

        return null;
    }
}
