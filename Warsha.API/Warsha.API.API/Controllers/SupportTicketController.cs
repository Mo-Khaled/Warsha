using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.SupportTicket;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class SupportTicketController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IEmailService _email;

    public SupportTicketController(WarshaDbContext context, ICurrentUserService currentUser, IEmailService email)
    {
        _context = context;
        _currentUser = currentUser;
        _email = email;
    }

    [HttpPost]
    public async Task<ActionResult<SupportTicketDto>> Create([FromBody] CreateSupportTicketRequest request)
    {
        if (!Enum.TryParse<SupportTicketCategory>(request.Category, out var category))
            throw new InvalidOperationException("Invalid category.");

        var ticket = new SupportTicket
        {
            UserId = _currentUser.UserId,
            Category = category,
            Subject = request.Subject,
            Message = request.Message
        };

        _context.SupportTickets.Add(ticket);

        var admins = await _context.Users
            .Where(u => u.Role.Name == "ADMIN")
            .Select(u => new { u.Id, u.Email })
            .ToListAsync();

        foreach (var admin in admins)
        {
            _context.Notifications.Add(new Notification
            {
                UserId = admin.Id,
                Type = NotificationType.ADMIN_ALERT,
                Title = "New Support Ticket",
                Message = $"{_currentUser.Email} submitted a ticket: {ticket.Subject}"
            });
        }

        await _context.SaveChangesAsync();

        foreach (var admin in admins)
        {
            await _email.SendEmailAsync(
                admin.Email,
                $"New support ticket: {ticket.Subject}",
                $"<p><strong>{_currentUser.Email}</strong> submitted a new {ticket.Category} ticket.</p><p>{ticket.Message}</p>");
        }

        return Ok(await GetTicketDto(ticket.Id));
    }

    [HttpGet]
    public async Task<ActionResult<List<SupportTicketDto>>> ListMine()
    {
        var tickets = await _context.SupportTickets
            .Include(t => t.User)
            .Where(t => t.UserId == _currentUser.UserId)
            .OrderByDescending(t => t.CreatedAt)
            .ToListAsync();

        return Ok(tickets.Select(ToDto).ToList());
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<SupportTicketDto>> Get(Guid id)
    {
        var ticket = await _context.SupportTickets
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id && t.UserId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Support ticket not found.");

        return Ok(ToDto(ticket));
    }

    [HttpPost("{id}/resolution-feedback")]
    public async Task<ActionResult<SupportTicketDto>> SubmitResolutionFeedback(
        Guid id,
        [FromBody] SubmitTicketResolutionFeedbackRequest request)
    {
        var ticket = await _context.SupportTickets
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id && t.UserId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Support ticket not found.");

        if (ticket.Status != SupportTicketStatus.RESOLVED || string.IsNullOrWhiteSpace(ticket.AdminResponse))
            throw new InvalidOperationException("Resolution feedback is only available after an admin resolves this ticket.");

        if (ticket.CustomerFeedbackAt != null)
            throw new InvalidOperationException("Resolution feedback has already been submitted for this response.");

        if (request.IsSolved && request.Rating is not (>= 1 and <= 5))
            throw new InvalidOperationException("A rating from 1 to 5 is required when the issue is solved.");

        var now = DateTime.UtcNow;
        ticket.CustomerConfirmedSolved = request.IsSolved;
        ticket.CustomerFeedback = string.IsNullOrWhiteSpace(request.Comment) ? null : request.Comment.Trim();
        ticket.CustomerFeedbackAt = now;

        if (request.IsSolved)
        {
            ticket.SatisfactionRating = request.Rating;
            ticket.Status = SupportTicketStatus.CLOSED;
        }
        else
        {
            ticket.SatisfactionRating = null;
            ticket.Status = SupportTicketStatus.IN_PROGRESS;
            ticket.ReopenedAt = now;

            if (ticket.ResolvedByAdminId.HasValue)
            {
                _context.Notifications.Add(new Notification
                {
                    UserId = ticket.ResolvedByAdminId.Value,
                    Type = NotificationType.ADMIN_ALERT,
                    Title = "Support ticket reopened",
                    Message = $"{ticket.User.Email} needs more help with: {ticket.Subject}"
                });
            }
        }

        await _context.SaveChangesAsync();
        return Ok(ToDto(ticket));
    }

    private async Task<SupportTicketDto> GetTicketDto(Guid id)
    {
        var ticket = await _context.SupportTickets
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id)
            ?? throw new KeyNotFoundException("Support ticket not found.");

        return ToDto(ticket);
    }

    private static SupportTicketDto ToDto(SupportTicket t) => new()
    {
        Id = t.Id, UserId = t.UserId, UserName = t.User.FullName, UserEmail = t.User.Email,
        Category = t.Category.ToString(), Subject = t.Subject, Message = t.Message,
        Status = t.Status.ToString(), AdminResponse = t.AdminResponse,
        ResolvedAt = t.ResolvedAt, CustomerConfirmedSolved = t.CustomerConfirmedSolved,
        SatisfactionRating = t.SatisfactionRating, CustomerFeedback = t.CustomerFeedback,
        CustomerFeedbackAt = t.CustomerFeedbackAt, ReopenedAt = t.ReopenedAt,
        CreatedAt = t.CreatedAt
    };
}
