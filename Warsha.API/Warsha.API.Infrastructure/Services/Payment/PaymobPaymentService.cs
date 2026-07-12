using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Configuration;
using Warsha.API.Application.Interfaces;
using PaymentGatewayEnum = Warsha.API.Domain.Enums.PaymentGateway;

namespace Warsha.API.Infrastructure.Services.Payment;

public class PaymobPaymentService : IPaymentGatewayService
{
    private readonly IHttpClientFactory _httpClientFactory;
    private readonly IConfiguration _config;

    public PaymobPaymentService(IHttpClientFactory httpClientFactory, IConfiguration config)
    {
        _httpClientFactory = httpClientFactory;
        _config = config;
    }

    public PaymentGatewayEnum Gateway => PaymentGatewayEnum.PAYMOB;

    public async Task<PaymentInitiationResult> InitiatePaymentAsync(PaymentRequest request)
    {
        var client = _httpClientFactory.CreateClient("Paymob");

        var authToken = await GetAuthTokenAsync(client);
        var orderId = await RegisterOrderAsync(client, authToken, request);
        var paymentKey = await GetPaymentKeyAsync(client, authToken, orderId, request);

        var iframeId = _config["Paymob:IframeId"];
        var redirectUrl = $"https://accept.paymob.com/api/acceptance/iframes/{iframeId}?payment_token={paymentKey}";

        return new PaymentInitiationResult
        {
            RedirectUrl = redirectUrl,
            GatewayOrderId = orderId,
            GatewayTransactionId = orderId
        };
    }

    public Task<PaymentVerificationResult> VerifyPaymentAsync(string transactionId)
    {
        return Task.FromResult(new PaymentVerificationResult
        {
            Success = false,
            GatewayTransactionId = transactionId
        });
    }

    public Task<bool> ValidateWebhookSignatureAsync(string payload, string signature)
    {
        var hmacSecret = _config["Paymob:HmacSecret"] ?? "";
        using var hmac = new HMACSHA512(Encoding.UTF8.GetBytes(hmacSecret));
        var computedHash = Convert.ToHexString(hmac.ComputeHash(Encoding.UTF8.GetBytes(payload))).ToLower();
        return Task.FromResult(computedHash == signature.ToLower());
    }

    public Task<WebhookEvent> ParseWebhookAsync(string payload)
    {
        using var doc = JsonDocument.Parse(payload);
        var root = doc.RootElement;
        var obj = root.GetProperty("obj");
        var success = obj.GetProperty("success").GetBoolean();

        var order = obj.GetProperty("order");
        var amountCents = obj.TryGetProperty("amount_cents", out var amountProp) ? amountProp.GetInt64() : 0;

        var webhookEvent = new WebhookEvent
        {
            Type = success ? "payment_success" : "payment_failed",
            GatewayTransactionId = order.GetProperty("id").GetInt64().ToString(),
            Amount = amountCents / 100m,
            Currency = obj.TryGetProperty("currency", out var currProp) ? currProp.GetString()?.ToUpper() : "EGP"
        };

        if (order.TryGetProperty("merchant_order_id", out var merchantOrderId))
        {
            webhookEvent.Metadata["subscription_id"] = merchantOrderId.GetString() ?? "";
        }

        return Task.FromResult(webhookEvent);
    }

    public Task CancelRecurringPaymentAsync(string gatewaySubscriptionId)
    {
        return Task.CompletedTask;
    }

    public Task<PaymentInitiationResult> InitiateSetupAsync(Guid userId, string? existingGatewayCustomerId, string? returnUrl)
    {
        throw new NotSupportedException($"{Gateway} does not support saving payment methods.");
    }

    private async Task<string> GetAuthTokenAsync(HttpClient client)
    {
        var response = await client.PostAsJsonAsync("/api/auth/tokens", new { api_key = _config["Paymob:ApiKey"] });
        response.EnsureSuccessStatusCode();
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return doc.RootElement.GetProperty("token").GetString()!;
    }

    private async Task<string> RegisterOrderAsync(HttpClient client, string authToken, PaymentRequest request)
    {
        var body = new
        {
            auth_token = authToken,
            delivery_needed = false,
            amount_cents = (int)(request.Amount * 100),
            currency = request.Currency,
            merchant_order_id = request.Metadata.GetValueOrDefault("subscription_id", Guid.NewGuid().ToString()),
            items = Array.Empty<object>()
        };

        var response = await client.PostAsJsonAsync("/api/ecommerce/orders", body);
        response.EnsureSuccessStatusCode();
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return doc.RootElement.GetProperty("id").ToString();
    }

    private async Task<string> GetPaymentKeyAsync(HttpClient client, string authToken, string orderId, PaymentRequest request)
    {
        var body = new
        {
            auth_token = authToken,
            amount_cents = (int)(request.Amount * 100),
            expiration = 3600,
            order_id = orderId,
            billing_data = new
            {
                first_name = "NA", last_name = "NA", email = "NA",
                phone_number = "NA", apartment = "NA", floor = "NA",
                street = "NA", building = "NA", shipping_method = "NA",
                postal_code = "NA", city = "NA", country = "NA", state = "NA"
            },
            currency = request.Currency,
            integration_id = int.Parse(_config["Paymob:IntegrationId"]!)
        };

        var response = await client.PostAsJsonAsync("/api/acceptance/payment_keys", body);
        response.EnsureSuccessStatusCode();
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return doc.RootElement.GetProperty("token").GetString()!;
    }
}
