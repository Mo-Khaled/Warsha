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

    public async Task<WebhookEvent> ParseWebhookAsync(string payload)
    {
        var stripeEvent = EventUtility.ParseEvent(payload);
        var webhookEvent = new WebhookEvent();

        switch (stripeEvent.Type)
        {
            case EventTypes.CheckoutSessionCompleted:
                var session = stripeEvent.Data.Object as Session;
                if (session?.Mode == "setup")
                    await PopulateSetupCompletedEventAsync(webhookEvent, session);
                else
                {
                    webhookEvent.Type = "payment_success";
                    webhookEvent.GatewayTransactionId = session?.PaymentIntentId ?? session?.Id ?? "";
                    webhookEvent.Amount = (decimal)(session?.AmountTotal ?? 0) / 100;
                    webhookEvent.Currency = session?.Currency?.ToUpper();
                    webhookEvent.Metadata = session?.Metadata ?? new Dictionary<string, string>();
                }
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

        return webhookEvent;
    }

    // A "setup" mode Checkout Session (started by InitiateSetupAsync) has no
    // charge to confirm — it resolves to a saved card via its SetupIntent,
    // which we resolve here so the caller can persist a PaymentMethod row
    // without needing to know anything about the Stripe API shape.
    private static async Task PopulateSetupCompletedEventAsync(WebhookEvent webhookEvent, Session session)
    {
        webhookEvent.Type = "payment_method_added";
        webhookEvent.Metadata = session.Metadata ?? new Dictionary<string, string>();
        webhookEvent.GatewayCustomerId = session.CustomerId;

        if (string.IsNullOrEmpty(session.SetupIntentId)) return;

        var setupIntent = await new SetupIntentService().GetAsync(session.SetupIntentId);
        if (string.IsNullOrEmpty(setupIntent.PaymentMethodId)) return;

        webhookEvent.GatewayPaymentMethodId = setupIntent.PaymentMethodId;

        var paymentMethod = await new PaymentMethodService().GetAsync(setupIntent.PaymentMethodId);
        webhookEvent.CardLast4 = paymentMethod.Card?.Last4;
        webhookEvent.CardBrand = paymentMethod.Card?.Brand;
        if (paymentMethod.Card is not null)
        {
            webhookEvent.CardExpiresAt = new DateTime((int)paymentMethod.Card.ExpYear, (int)paymentMethod.Card.ExpMonth, 1)
                .AddMonths(1).AddDays(-1);
        }
    }

    public async Task CancelRecurringPaymentAsync(string gatewaySubscriptionId)
    {
        var service = new Stripe.SubscriptionService();
        await service.CancelAsync(gatewaySubscriptionId);
    }

    public async Task<PaymentInitiationResult> InitiateSetupAsync(Guid userId, string? existingGatewayCustomerId, string? returnUrl)
    {
        var customerId = existingGatewayCustomerId;
        if (string.IsNullOrEmpty(customerId))
        {
            var customer = await new CustomerService().CreateAsync(new CustomerCreateOptions
            {
                Metadata = new Dictionary<string, string> { ["user_id"] = userId.ToString() }
            });
            customerId = customer.Id;
        }

        var options = new SessionCreateOptions
        {
            Mode = "setup",
            Customer = customerId,
            PaymentMethodTypes = new List<string> { "card" },
            SuccessUrl = _config["Stripe:SuccessUrl"] + "?session_id={CHECKOUT_SESSION_ID}",
            CancelUrl = _config["Stripe:CancelUrl"],
            Metadata = new Dictionary<string, string> { ["user_id"] = userId.ToString() }
        };

        var session = await new SessionService().CreateAsync(options);

        return new PaymentInitiationResult
        {
            RedirectUrl = session.Url,
            GatewayOrderId = session.Id,
            GatewayTransactionId = session.Id
        };
    }
}
