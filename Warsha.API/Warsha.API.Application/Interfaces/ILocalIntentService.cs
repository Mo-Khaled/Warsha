namespace Warsha.API.Application.Interfaces;

/// <summary>
/// Detects context-independent chit-chat (greeting/thanks/goodbye) locally,
/// without calling the AI provider.
/// </summary>
public interface ILocalIntentService
{
    /// <summary>Returns a canned reply for chit-chat, or null to send the question to the AI provider as normal.</summary>
    string? DetectCannedReply(string question);
}
