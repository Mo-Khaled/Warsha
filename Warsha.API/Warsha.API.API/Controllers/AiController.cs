using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.AI;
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

    public AiController(
        WarshaDbContext context,
        ICurrentUserService currentUser,
        IFeatureGateService featureGate,
        IAiService aiService)
    {
        _context = context;
        _currentUser = currentUser;
        _featureGate = featureGate;
        _aiService = aiService;
    }

    private const int MaxHistoryTurns = 12;

    [HttpPost("ask")]
    public async Task<ActionResult<AiResponseDto>> Ask([FromBody] AskAiRequest request)
    {
        if (!await _featureGate.CanUseAiChatAsync(_currentUser.UserId))
        {
            var remaining = await _featureGate.GetRemainingAiMessagesAsync(_currentUser.UserId);
            throw new InvalidOperationException($"Daily AI message limit reached ({remaining} remaining). Upgrade to Premium for unlimited access.");
        }

        var (conversation, priorTurns) = await LoadOrStartConversationAsync(request);

        _context.AiMessages.Add(new AiMessage
        {
            ConversationId = conversation.Id,
            Role = AiMessageRole.USER,
            Message = request.Question
        });
        await _context.SaveChangesAsync();

        var (vehicleContext, historyDigest) = await BuildVehicleContextAsync(conversation.VehicleId);

        var aiResponse = await _aiService.AskAsync(
            new AiAskContext(request.Question, vehicleContext, historyDigest, priorTurns));

        _context.AiMessages.Add(new AiMessage
        {
            ConversationId = conversation.Id,
            Role = AiMessageRole.ASSISTANT,
            Message = aiResponse
        });

        await _context.SaveChangesAsync();

        return Ok(new AiResponseDto
        {
            ConversationId = conversation.Id,
            Response = aiResponse
        });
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
    private async Task<(string? VehicleContext, string? HistoryDigest)> BuildVehicleContextAsync(Guid? vehicleId)
    {
        if (vehicleId is null) return (null, null);

        var vehicle = await _context.Vehicles
            .Where(v => v.Id == vehicleId.Value)
            .Select(v => new { v.Brand.Name, ModelName = v.Model.Name, v.Year, v.Mileage })
            .FirstOrDefaultAsync();
        if (vehicle is null) return (null, null);

        var vehicleContext = $"{vehicle.Name} {vehicle.ModelName} ({vehicle.Year}), {vehicle.Mileage:N0} km on the odometer";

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

        return (vehicleContext, historyDigest);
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
                VehicleInfo = c.Vehicle != null ? c.Vehicle.Brand.Name + " " + c.Vehicle.Model.Name : null,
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
            .FirstOrDefaultAsync(c => c.Id == id && c.UserId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Conversation not found.");

        return Ok(new AiConversationDto
        {
            Id = conversation.Id,
            VehicleId = conversation.VehicleId,
            VehicleInfo = conversation.Vehicle != null
                ? conversation.Vehicle.Brand.Name + " " + conversation.Vehicle.Model.Name
                : null,
            Messages = conversation.Messages.Select(m => new AiMessageDto
            {
                Id = m.Id, Role = m.Role.ToString(), Message = m.Message, CreatedAt = m.CreatedAt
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
