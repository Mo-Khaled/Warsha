using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Payment;
using Warsha.API.Application.DTOs.Subscription;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class SubscriptionController : ControllerBase
{
    private readonly ISubscriptionService _subscriptionService;
    private readonly IFeatureGateService _featureGate;
    private readonly ICurrentUserService _currentUser;
    private readonly WarshaDbContext _context;

    public SubscriptionController(
        ISubscriptionService subscriptionService,
        IFeatureGateService featureGate,
        ICurrentUserService currentUser,
        WarshaDbContext context)
    {
        _subscriptionService = subscriptionService;
        _featureGate = featureGate;
        _currentUser = currentUser;
        _context = context;
    }

    [HttpGet("plans")]
    [AllowAnonymous]
    public async Task<ActionResult<List<SubscriptionPlanDto>>> GetPlans([FromQuery] string? role)
    {
        var plans = await _subscriptionService.GetAvailablePlansAsync(role);
        return Ok(plans);
    }

    [HttpGet("my")]
    public async Task<ActionResult<UserSubscriptionDto>> GetMySubscription()
    {
        var sub = await _subscriptionService.GetActiveSubscriptionAsync(_currentUser.UserId);
        if (sub is null) return Ok(new { tier = "FREE", message = "No active subscription." });
        return Ok(sub);
    }

    [HttpPost("subscribe")]
    public async Task<ActionResult<SubscriptionCheckoutResponse>> Subscribe([FromBody] SubscribeRequest request)
    {
        var result = await _subscriptionService.SubscribeAsync(_currentUser.UserId, request);
        return Ok(result);
    }

    [HttpPost("cancel")]
    public async Task<IActionResult> Cancel([FromBody] CancelSubscriptionRequest request)
    {
        await _subscriptionService.CancelSubscriptionAsync(_currentUser.UserId, request);
        return Ok(new { message = "Subscription cancelled successfully." });
    }

    [HttpGet("transactions")]
    public async Task<ActionResult<List<PaymentTransactionDto>>> GetTransactions()
    {
        var transactions = await _context.PaymentTransactions
            .Where(t => t.UserId == _currentUser.UserId)
            .OrderByDescending(t => t.CreatedAt)
            .Select(t => new PaymentTransactionDto
            {
                Id = t.Id,
                Gateway = t.Gateway.ToString(),
                GatewayTransactionId = t.GatewayTransactionId,
                Amount = t.AmountEgp,
                Currency = t.Currency,
                Status = t.Status.ToString(),
                PaidAt = t.PaidAt,
                CreatedAt = t.CreatedAt
            }).ToListAsync();

        return Ok(transactions);
    }

    [HttpGet("features")]
    public async Task<ActionResult<FeatureAccessDto>> GetFeatures()
    {
        var features = await _featureGate.GetAllFeaturesAsync(_currentUser.UserId);
        return Ok(features);
    }
}
