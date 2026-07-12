using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Payment;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class PaymentController : ControllerBase
{
    private readonly ISubscriptionService _subscriptionService;
    private readonly ICurrentUserService _currentUser;
    private readonly WarshaDbContext _context;

    public PaymentController(
        ISubscriptionService subscriptionService,
        ICurrentUserService currentUser,
        WarshaDbContext context)
    {
        _subscriptionService = subscriptionService;
        _currentUser = currentUser;
        _context = context;
    }

    [HttpPost("webhook/stripe")]
    [AllowAnonymous]
    public async Task<IActionResult> StripeWebhook()
    {
        var payload = await new StreamReader(HttpContext.Request.Body).ReadToEndAsync();
        var signature = Request.Headers["Stripe-Signature"].FirstOrDefault() ?? "";
        await _subscriptionService.ProcessGatewayWebhookAsync(PaymentGateway.STRIPE, payload, signature);
        return Ok();
    }

    [HttpPost("webhook/paymob")]
    [AllowAnonymous]
    public async Task<IActionResult> PaymobWebhook()
    {
        var payload = await new StreamReader(HttpContext.Request.Body).ReadToEndAsync();
        var signature = Request.Query["hmac"].FirstOrDefault() ?? "";
        await _subscriptionService.ProcessGatewayWebhookAsync(PaymentGateway.PAYMOB, payload, signature);
        return Ok();
    }

    [HttpPost("webhook/fawry")]
    [AllowAnonymous]
    public async Task<IActionResult> FawryWebhook()
    {
        var payload = await new StreamReader(HttpContext.Request.Body).ReadToEndAsync();
        var signature = Request.Query["signature"].FirstOrDefault() ?? "";
        await _subscriptionService.ProcessGatewayWebhookAsync(PaymentGateway.FAWRY, payload, signature);
        return Ok();
    }

    [HttpGet("callback")]
    [AllowAnonymous]
    public IActionResult PaymentCallback([FromQuery] string? status, [FromQuery] string? session_id)
    {
        return Ok(new { message = "Payment processed.", status, session_id });
    }

    [HttpGet("methods")]
    [Authorize]
    public async Task<ActionResult<List<PaymentMethodDto>>> GetPaymentMethods()
    {
        var methods = await _context.PaymentMethods
            .Where(m => m.UserId == _currentUser.UserId)
            .Select(m => new PaymentMethodDto
            {
                Id = m.Id,
                Gateway = m.Gateway.ToString(),
                CardLast4 = m.CardLast4,
                CardBrand = m.CardBrand,
                IsDefault = m.IsDefault
            }).ToListAsync();

        return Ok(methods);
    }

    [HttpDelete("methods/{id}")]
    [Authorize]
    public async Task<IActionResult> DeletePaymentMethod(Guid id)
    {
        var method = await _context.PaymentMethods
            .FirstOrDefaultAsync(m => m.Id == id && m.UserId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Payment method not found.");

        _context.PaymentMethods.Remove(method);
        await _context.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("methods/setup")]
    [Authorize]
    public async Task<ActionResult<AddPaymentMethodResponse>> SetupPaymentMethod([FromBody] AddPaymentMethodRequest request)
    {
        var result = await _subscriptionService.CreatePaymentMethodSetupAsync(_currentUser.UserId, request.ReturnUrl);
        return Ok(result);
    }

    [HttpPut("methods/{id}/default")]
    [Authorize]
    public async Task<IActionResult> SetDefaultPaymentMethod(Guid id)
    {
        var methods = await _context.PaymentMethods
            .Where(m => m.UserId == _currentUser.UserId)
            .ToListAsync();

        var target = methods.FirstOrDefault(m => m.Id == id)
            ?? throw new KeyNotFoundException("Payment method not found.");

        foreach (var method in methods)
            method.IsDefault = method.Id == target.Id;

        await _context.SaveChangesAsync();
        return NoContent();
    }
}
