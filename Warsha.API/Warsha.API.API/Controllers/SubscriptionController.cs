using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Warsha.API.Application.DTOs.Subscription;
using Warsha.API.Application.Interfaces;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class SubscriptionController : ControllerBase
{
    private readonly ISubscriptionService _subscriptionService;
    private readonly IFeatureGateService _featureGate;
    private readonly ICurrentUserService _currentUser;

    public SubscriptionController(
        ISubscriptionService subscriptionService,
        IFeatureGateService featureGate,
        ICurrentUserService currentUser)
    {
        _subscriptionService = subscriptionService;
        _featureGate = featureGate;
        _currentUser = currentUser;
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

    // Called both right after a native purchase completes and again for each
    // purchase the client's restorePurchases() surfaces — verifying a token
    // is the same work either way, so one endpoint covers both flows.
    [HttpPost("verify-purchase")]
    public async Task<ActionResult<UserSubscriptionDto>> VerifyPurchase([FromBody] VerifyPurchaseRequest request)
    {
        var result = await _subscriptionService.VerifyPurchaseAsync(_currentUser.UserId, request);
        return Ok(result);
    }

    [HttpGet("features")]
    public async Task<ActionResult<FeatureAccessDto>> GetFeatures()
    {
        var features = await _featureGate.GetAllFeaturesAsync(_currentUser.UserId);
        return Ok(features);
    }
}
