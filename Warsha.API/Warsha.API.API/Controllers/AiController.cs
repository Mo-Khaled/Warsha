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

    [HttpPost("ask")]
    public async Task<ActionResult<AiResponseDto>> Ask([FromBody] AskAiRequest request)
    {
        if (!await _featureGate.CanUseAiChatAsync(_currentUser.UserId))
        {
            var remaining = await _featureGate.GetRemainingAiMessagesAsync(_currentUser.UserId);
            throw new InvalidOperationException($"Daily AI message limit reached ({remaining} remaining). Upgrade to Premium for unlimited access.");
        }

        var conversation = new AiConversation
        {
            UserId = _currentUser.UserId,
            VehicleId = request.VehicleId
        };

        _context.AiConversations.Add(conversation);
        await _context.SaveChangesAsync();

        _context.AiMessages.Add(new AiMessage
        {
            ConversationId = conversation.Id,
            Role = AiMessageRole.USER,
            Message = request.Question
        });

        var vehicleContext = request.VehicleId.HasValue
            ? await _context.Vehicles
                .Where(v => v.Id == request.VehicleId.Value)
                .Select(v => v.Brand.Name + " " + v.Model.Name)
                .FirstOrDefaultAsync()
            : null;

        var aiResponse = await _aiService.AskAsync(request.Question, vehicleContext);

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
