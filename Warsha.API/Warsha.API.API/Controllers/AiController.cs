using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.AI;
using Warsha.API.Application.Exceptions;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class AiController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IFeatureGateService _featureGate;
    private readonly IAiService _aiService;
    private readonly ICacheService _cache;
    private readonly ILocalIntentService _localIntent;

    public AiController(
        WarshaDbContext context,
        ICurrentUserService currentUser,
        IFeatureGateService featureGate,
        IAiService aiService,
        ICacheService cache,
        ILocalIntentService localIntent)
    {
        _context = context;
        _currentUser = currentUser;
        _featureGate = featureGate;
        _aiService = aiService;
        _cache = cache;
        _localIntent = localIntent;
    }

    private const int MaxHistoryTurns = 12;
    private const int QuotaLockRetries = 3;
    private static readonly TimeSpan QuotaLockExpiry = TimeSpan.FromSeconds(10);
    private static readonly TimeSpan QuotaLockRetryDelay = TimeSpan.FromMilliseconds(50);

    // Keywords (EN + AR) that signal the question is about maintenance/service
    // history — only then is the booking-history digest worth its tokens.
    private static readonly string[] HistoryRelevantKeywords =
    {
        "service", "oil", "brake", "tire", "tyre", "mileage", "history", "maintenance",
        "booking", "booked", "workshop", "repair", "replace", "inspection", "appointment",
        "خدمة", "زيت", "فرامل", "كفرات", "صيانة", "حجز", "ورشة", "تصليح", "فحص"
    };

    [HttpPost("ask")]
    [EnableRateLimiting("ai-ask")]
    public async Task<ActionResult<AiResponseDto>> Ask([FromBody] AskAiRequest request)
    {
        var (conversation, priorTurns) = await LoadOrStartConversationAsync(request);

        var cannedReply = _localIntent.DetectCannedReply(request.Question);
        if (cannedReply is not null)
        {
            // Two separate SaveChangesAsync calls, not AddRange + one call —
            // WarshaDbContext stamps CreatedAt = DateTime.UtcNow for every
            // newly-added entity in the same SaveChanges loop, so a single
            // batched save can give both messages the same (or misordered)
            // timestamp and the reply can render before the user's own
            // message once the conversation is re-fetched sorted by
            // CreatedAt. Saving them sequentially guarantees the user
            // message's timestamp is strictly earlier.
            _context.AiMessages.Add(new AiMessage
            {
                ConversationId = conversation.Id,
                Role = AiMessageRole.USER,
                Message = request.Question,
                HandledLocally = true
            });
            await _context.SaveChangesAsync();

            _context.AiMessages.Add(new AiMessage
            {
                ConversationId = conversation.Id,
                Role = AiMessageRole.ASSISTANT,
                Message = cannedReply,
                HandledLocally = true
            });
            await _context.SaveChangesAsync();

            return Ok(new AiResponseDto
            {
                ConversationId = conversation.Id,
                Response = cannedReply,
                Sources = []
            });
        }

        // Serializes the quota-check + first-message-insert for this user so
        // concurrent requests (double-tap send, a buggy client retry) can't
        // all pass the daily-limit check before any of their messages commit.
        // Unlike the idempotency lock, this one fails closed: a quota gate
        // that can be skipped under contention isn't a real limit, so a
        // request that can't get the lock after a few short retries is
        // rejected rather than let through unchecked.
        var quotaLockKey = $"lock:ai-quota:{_currentUser.UserId}";
        if (!await AcquireQuotaLockAsync(quotaLockKey))
        {
            throw new ApiException(
                StatusCodes.Status503ServiceUnavailable,
                ApiErrorCodes.AiQuotaLockUnavailable,
                "Could not verify your AI message quota right now. Please try again.");
        }
        try
        {
            if (!await _featureGate.CanUseAiChatAsync(_currentUser.UserId))
            {
                var remaining = await _featureGate.GetRemainingAiMessagesAsync(_currentUser.UserId);
                throw new ApiException(
                    StatusCodes.Status409Conflict,
                    ApiErrorCodes.AiDailyLimitReached,
                    $"{remaining}");
            }

            _context.AiMessages.Add(new AiMessage
            {
                ConversationId = conversation.Id,
                Role = AiMessageRole.USER,
                Message = request.Question
            });
            await _context.SaveChangesAsync();
        }
        finally
        {
            await _cache.UnlockAsync(quotaLockKey);
        }

        var (vehicleContext, vehicle, historyDigest) =
            await BuildVehicleContextAsync(conversation.VehicleId, request.Question);

        var aiResponse = await _aiService.AskAsync(
            new AiAskContext(
                request.Question,
                vehicleContext,
                vehicle,
                historyDigest,
                priorTurns,
                request.UiLanguage));

        var safeSources = SanitizeSources(aiResponse.Sources);
        var assistantMessage = new AiMessage
        {
            ConversationId = conversation.Id,
            Role = AiMessageRole.ASSISTANT,
            Message = aiResponse.Text,
            TotalTokens = aiResponse.TotalTokens,
            CostUsd = aiResponse.CostUsd,
            Sources = safeSources
                .Select((source, index) => new AiMessageSource
                {
                    Title = source.Title,
                    Url = source.Url,
                    SortOrder = index
                })
                .ToList()
        };
        _context.AiMessages.Add(assistantMessage);

        await _context.SaveChangesAsync();

        return Ok(new AiResponseDto
        {
            ConversationId = conversation.Id,
            Response = aiResponse.Text,
            Sources = safeSources
                .Select(source => new AiSourceDto { Title = source.Title, Url = source.Url })
                .ToList()
        });
    }

    private static IReadOnlyList<AiSource> SanitizeSources(
        IReadOnlyList<AiSource> sources)
    {
        var seenUrls = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        return sources
            .Where(source =>
                source.Title.Length is > 0 and <= 300
                && source.Url.Length <= 2048
                && Uri.TryCreate(source.Url, UriKind.Absolute, out var uri)
                && uri.Scheme == Uri.UriSchemeHttps
                && seenUrls.Add(uri.AbsoluteUri))
            .Take(3)
            .ToList();
    }

    /// <summary>
    /// Retries acquiring the per-user quota lock a few times before giving up,
    /// so a briefly-held lock from a near-simultaneous request doesn't
    /// immediately fall through to an unchecked quota gate.
    /// </summary>
    private async Task<bool> AcquireQuotaLockAsync(string key)
    {
        for (var attempt = 0; attempt < QuotaLockRetries; attempt++)
        {
            if (await _cache.LockAsync(key, QuotaLockExpiry)) return true;
            await Task.Delay(QuotaLockRetryDelay);
        }

        return false;
    }

    /// <summary>
    /// Resolves the conversation this message belongs to — loading an existing
    /// one (and snapshotting its prior turns before the new message is added,
    /// so the new message can't leak into its own "history" via the EF change
    /// tracker) or starting a new one when no ConversationId was given.
    /// </summary>
    private async Task<(AiConversation Conversation, List<AiTurn> PriorTurns)> LoadOrStartConversationAsync(
        AskAiRequest request)
    {
        if (!request.ConversationId.HasValue)
        {
            var newConversation = new AiConversation
            {
                UserId = _currentUser.UserId,
                VehicleId = request.VehicleId
            };
            _context.AiConversations.Add(newConversation);
            await _context.SaveChangesAsync();
            return (newConversation, []);
        }

        var conversation = await _context.AiConversations
            .Include(c => c.Messages.OrderBy(m => m.CreatedAt))
            .FirstOrDefaultAsync(c => c.Id == request.ConversationId.Value && c.UserId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Conversation not found.");

        var priorTurns = conversation.Messages
            .OrderBy(m => m.CreatedAt)
            .TakeLast(MaxHistoryTurns)
            .Select(m => new AiTurn(m.Role == AiMessageRole.USER, m.Message))
            .ToList();

        return (conversation, priorTurns);
    }

    /// <summary>
    /// Builds this vehicle's context string (brand/model/year/mileage) plus a
    /// short digest of its own recent booking history, for use as the AI's
    /// "RAG" grounding — a plain scoped SQL query, not a vector store.
    /// </summary>
    private async Task<(string? VehicleContext, AiVehicleContext? Vehicle, string? HistoryDigest)>
        BuildVehicleContextAsync(Guid? vehicleId, string question)
    {
        if (vehicleId is null) return (null, null, null);

        var vehicle = await _context.Vehicles
            .Where(v => v.Id == vehicleId.Value)
            .Select(v => new
            {
                v.BrandId,
                v.ModelId,
                BrandName = v.Brand.Name,
                BrandNameAr = v.Brand.NameAr,
                ModelName = v.Model.Name,
                ModelNameAr = v.Model.NameAr,
                v.Year,
                v.Mileage
            })
            .FirstOrDefaultAsync();
        if (vehicle is null) return (null, null, null);

        var identity = new AiVehicleContext(
            vehicle.BrandId,
            vehicle.ModelId,
            vehicle.BrandName,
            string.IsNullOrWhiteSpace(vehicle.BrandNameAr) ? vehicle.BrandName : vehicle.BrandNameAr,
            vehicle.ModelName,
            string.IsNullOrWhiteSpace(vehicle.ModelNameAr) ? vehicle.ModelName : vehicle.ModelNameAr,
            vehicle.Year,
            vehicle.Mileage);
        var vehicleContext =
            $"{identity.BrandName} {identity.ModelName} ({identity.Year}), {identity.Mileage:N0} km on the odometer";

        // Skip the booking-history query/tokens entirely unless the question
        // actually looks maintenance/history-related — no point grounding
        // "why does my steering wheel shake" in unrelated service history.
        var isHistoryRelevant = HistoryRelevantKeywords.Any(k => question.Contains(k, StringComparison.OrdinalIgnoreCase));
        if (!isHistoryRelevant) return (vehicleContext, identity, null);

        var recentBookings = await _context.Bookings
            .Where(b => b.VehicleId == vehicleId.Value)
            .OrderByDescending(b => b.BookingDate)
            .Take(5)
            .Select(b => new
            {
                b.BookingDate,
                ServiceName = b.Service.Name,
                WorkshopName = b.Workshop.Name,
                b.Status
            })
            .ToListAsync();

        var historyDigest = recentBookings.Count == 0
            ? null
            : string.Join("\n", recentBookings.Select(b =>
                $"{b.BookingDate:yyyy-MM-dd}: {b.ServiceName} at {b.WorkshopName} ({b.Status})"));

        return (vehicleContext, identity, historyDigest);
    }

    [HttpGet("conversations")]
    public async Task<ActionResult<List<AiConversationSummaryDto>>> GetConversations()
    {
        var conversations = await _context.AiConversations
            .Include(c => c.Vehicle).ThenInclude(v => v!.Brand)
            .Include(c => c.Vehicle).ThenInclude(v => v!.Model)
            .Include(c => c.Messages)
            .Where(c => c.UserId == _currentUser.UserId)
            .OrderByDescending(c => c.CreatedAt)
            .Select(c => new AiConversationSummaryDto
            {
                Id = c.Id,
                VehicleId = c.VehicleId,
                VehicleInfo = c.Vehicle != null
                    ? c.Vehicle.Brand.Name + " " + c.Vehicle.Model.Name + " " + c.Vehicle.Year
                    : null,
                VehicleInfoAr = c.Vehicle != null
                    ? (string.IsNullOrEmpty(c.Vehicle.Brand.NameAr)
                        ? c.Vehicle.Brand.Name
                        : c.Vehicle.Brand.NameAr)
                      + " "
                      + (string.IsNullOrEmpty(c.Vehicle.Model.NameAr)
                          ? c.Vehicle.Model.Name
                          : c.Vehicle.Model.NameAr)
                      + " "
                      + c.Vehicle.Year
                    : null,
                LastMessage = c.Messages.OrderByDescending(m => m.CreatedAt).Select(m => m.Message).FirstOrDefault(),
                CreatedAt = c.CreatedAt
            }).ToListAsync();

        return Ok(conversations);
    }

    [HttpGet("conversations/{id}")]
    public async Task<ActionResult<AiConversationDto>> GetConversation(Guid id)
    {
        var conversation = await _context.AiConversations
            .Include(c => c.Vehicle).ThenInclude(v => v!.Brand)
            .Include(c => c.Vehicle).ThenInclude(v => v!.Model)
            .Include(c => c.Messages.OrderBy(m => m.CreatedAt))
                .ThenInclude(m => m.Sources.OrderBy(source => source.SortOrder))
            .FirstOrDefaultAsync(c => c.Id == id && c.UserId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Conversation not found.");

        return Ok(new AiConversationDto
        {
            Id = conversation.Id,
            VehicleId = conversation.VehicleId,
            VehicleInfo = conversation.Vehicle != null
                ? conversation.Vehicle.Brand.Name + " " + conversation.Vehicle.Model.Name + " " + conversation.Vehicle.Year
                : null,
            VehicleInfoAr = conversation.Vehicle != null
                ? (string.IsNullOrWhiteSpace(conversation.Vehicle.Brand.NameAr)
                    ? conversation.Vehicle.Brand.Name
                    : conversation.Vehicle.Brand.NameAr)
                  + " "
                  + (string.IsNullOrWhiteSpace(conversation.Vehicle.Model.NameAr)
                      ? conversation.Vehicle.Model.Name
                      : conversation.Vehicle.Model.NameAr)
                  + " "
                  + conversation.Vehicle.Year
                : null,
            Messages = conversation.Messages.Select(m => new AiMessageDto
            {
                Id = m.Id,
                Role = m.Role.ToString(),
                Message = m.Message,
                CreatedAt = m.CreatedAt,
                Sources = m.Sources
                    .OrderBy(source => source.SortOrder)
                    .Take(3)
                    .Select(source => new AiSourceDto { Title = source.Title, Url = source.Url })
                    .ToList()
            }).ToList(),
            CreatedAt = conversation.CreatedAt
        });
    }

    [HttpDelete("conversations/{id}")]
    public async Task<IActionResult> DeleteConversation(Guid id)
    {
        var conversation = await _context.AiConversations
            .FirstOrDefaultAsync(c => c.Id == id && c.UserId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Conversation not found.");

        _context.AiConversations.Remove(conversation);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
