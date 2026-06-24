using Microsoft.Extensions.Configuration;
using Stripe;
using Stripe.Checkout;
using Warsha.API.Application.Interfaces;
using PaymentGatewayEnum = Warsha.API.Domain.Enums.PaymentGateway;

namespace Warsha.API.Infrastructure.Services.Payment;

public class StripePaymentService : IPaymentGatewayService
{
    private readonly IConfiguration _config;

    public StripePaymentService(IConfiguration config)
    {
        _config = config;
        StripeConfiguration.ApiKey = _config["Stripe:SecretKey"];
    }

    public PaymentGatewayEnum Gateway => PaymentGatewayEnum.STRIPE;

    public async Task<PaymentInitiationResult> InitiatePaymentAsync(PaymentRequest request)
    {
        var options = new SessionCreateOptions
        {
            PaymentMethodTypes = new List<string> { "card" },
            LineItems = new List<SessionLineItemOptions>
            {
                new()
                {
                    PriceData = new SessionLineItemPriceDataOptions
                    {
                        Currency = request.Currency.ToLower(),
                        UnitAmount = (long)(request.Amount * 100),
                        ProductData = new SessionLineItemPriceDataProductDataOptions
                        {
                            Name = request.Description
                        }
                    },
                    Quantity = 1
                }
            },
            Mode = "payment",
            SuccessUrl = _config["Stripe:SuccessUrl"] + "?session_id={CHECKOUT_SESSION_ID}",
            CancelUrl = _config["Stripe:CancelUrl"],
            Metadata = request.Metadata
        };

        var service = new SessionService();
        var session = await service.CreateAsync(options);

        return new PaymentInitiationResult
        {
            RedirectUrl = session.Url,
            GatewayOrderId = session.Id,
            GatewayTransactionId = session.PaymentIntentId ?? session.Id
        };
    }

    public async Task<PaymentVerificationResult> VerifyPaymentAsync(string transactionId)
    {
        var service = new SessionService();
        var session = await service.GetAsync(transactionId);

        return new PaymentVerificationResult
        {
            Success = session.PaymentStatus == "paid",
            GatewayTransactionId = session.PaymentIntentId ?? session.Id,
            Amount = (decimal)(session.AmountTotal ?? 0) / 100
        };
    }

    public Task<bool> ValidateWebhookSignatureAsync(string payload, string signature)
    {
        try
        {
            EventUtility.ConstructEvent(payload, signature, _config["Stripe:WebhookSecret"]);
            return Task.FromResult(true);
        }
        catch
        {
            return Task.FromResult(false);
        }
    }

    public Task<WebhookEvent> ParseWebhookAsync(string payload)
    {
        var stripeEvent = EventUtility.ParseEvent(payload);
        var webhookEvent = new WebhookEvent();

        switch (stripeEvent.Type)
        {
            case EventTypes.CheckoutSessionCompleted:
                var session = stripeEvent.Data.Object as Session;
                webhookEvent.Type = "payment_success";
                webhookEvent.GatewayTransactionId = session?.PaymentIntentId ?? session?.Id ?? "";
                webhookEvent.Amount = (decimal)(session?.AmountTotal ?? 0) / 100;
                webhookEvent.Currency = session?.Currency?.ToUpper();
                webhookEvent.Metadata = session?.Metadata ?? new Dictionary<string, string>();
                break;

            case EventTypes.InvoicePaymentFailed:
                webhookEvent.Type = "payment_failed";
                break;

            case EventTypes.CustomerSubscriptionDeleted:
                var sub = stripeEvent.Data.Object as Subscription;
                webhookEvent.Type = "subscription_cancelled";
                webhookEvent.GatewaySubscriptionId = sub?.Id;
                break;

            default:
                webhookEvent.Type = stripeEvent.Type;
                break;
        }

        return Task.FromResult(webhookEvent);
    }

    public async Task CancelRecurringPaymentAsync(string gatewaySubscriptionId)
    {
        var service = new Stripe.SubscriptionService();
        await service.CancelAsync(gatewaySubscriptionId);
    }
}
