using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.SupportTicket;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin/support-tickets")]
[Authorize(Roles = "ADMIN")]
public class AdminSupportTicketController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IAuditService _audit;
    private readonly IEmailService _email;

    public AdminSupportTicketController(
        WarshaDbContext context,
        ICurrentUserService currentUser,
        IAuditService audit,
        IEmailService email)
    {
        _context = context;
        _currentUser = currentUser;
        _audit = audit;
        _email = email;
    }

    [HttpGet]
    public async Task<ActionResult<List<SupportTicketDto>>> List(
        [FromQuery] string? status, [FromQuery] int page = 1, [FromQuery] int pageSize = 20)
    {
        var query = _context.SupportTickets.Include(t => t.User).AsQueryable();

        if (!string.IsNullOrWhiteSpace(status) && Enum.TryParse<SupportTicketStatus>(status, out var parsedStatus))
            query = query.Where(t => t.Status == parsedStatus);

        query = query.OrderByDescending(t => t.CreatedAt);

        var totalCount = await query.CountAsync();

        var tickets = await query
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        Response.Headers["X-Total-Count"] = totalCount.ToString();
        return Ok(tickets.Select(ToDto).ToList());
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<SupportTicketDto>> Get(Guid id)
    {
        var ticket = await _context.SupportTickets
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id)
            ?? throw new KeyNotFoundException("Support ticket not found.");

        return Ok(ToDto(ticket));
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<SupportTicketDto>> Resolve(Guid id, [FromBody] ResolveSupportTicketRequest request)
    {
        if (!Enum.TryParse<SupportTicketStatus>(request.Status, out var status))
            throw new InvalidOperationException("Invalid status.");

        var ticket = await _context.SupportTickets
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id)
            ?? throw new KeyNotFoundException("Support ticket not found.");

        ticket.Status = status;
        ticket.AdminResponse = request.AdminResponse ?? ticket.AdminResponse;

        if (status == SupportTicketStatus.RESOLVED)
        {
            ticket.ResolvedByAdminId = _currentUser.UserId;
            ticket.ResolvedAt = DateTime.UtcNow;
            ticket.CustomerConfirmedSolved = null;
            ticket.SatisfactionRating = null;
            ticket.CustomerFeedback = null;
            ticket.CustomerFeedbackAt = null;
            ticket.ReopenedAt = null;
        }

        await _context.SaveChangesAsync();
        await _audit.LogAsync("ResolveSupportTicket", "SupportTicket", id, request.AdminResponse);

        if (status == SupportTicketStatus.RESOLVED)
        {
            await _email.SendEmailAsync(
                ticket.User.Email,
                $"Update on your support ticket: {ticket.Subject}",
                $"<p>Your ticket has been resolved.</p><p>{ticket.AdminResponse}</p>");
        }

        return Ok(ToDto(ticket));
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
