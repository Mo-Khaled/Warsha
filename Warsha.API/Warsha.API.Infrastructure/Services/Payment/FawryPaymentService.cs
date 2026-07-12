using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.Configuration;
using Warsha.API.Application.Interfaces;
using PaymentGatewayEnum = Warsha.API.Domain.Enums.PaymentGateway;

namespace Warsha.API.Infrastructure.Services.Payment;

public class FawryPaymentService : IPaymentGatewayService
{
    private readonly IHttpClientFactory _httpClientFactory;
    private readonly IConfiguration _config;

    public FawryPaymentService(IHttpClientFactory httpClientFactory, IConfiguration config)
    {
        _httpClientFactory = httpClientFactory;
        _config = config;
    }

    public PaymentGatewayEnum Gateway => PaymentGatewayEnum.FAWRY;

    public async Task<PaymentInitiationResult> InitiatePaymentAsync(PaymentRequest request)
    {
        var client = _httpClientFactory.CreateClient("Fawry");
        var merchantCode = _config["Fawry:MerchantCode"]!;
        var securityKey = _config["Fawry:SecurityKey"]!;
        var merchantRefNum = request.Metadata.GetValueOrDefault("transaction_id", Guid.NewGuid().ToString());

        var signatureRaw = $"{merchantCode}{merchantRefNum}{request.Amount:F2}{request.Currency}{securityKey}";
        var signature = ComputeSha256(signatureRaw);

        var body = new
        {
            merchantCode,
            merchantRefNum,
            customerMobile = "01000000000",
            customerEmail = "customer@warsha.app",
            paymentAmount = request.Amount,
            currencyCode = request.Currency,
            description = request.Description,
            paymentExpiry = DateTimeOffset.UtcNow.AddHours(24).ToUnixTimeMilliseconds(),
            chargeItems = new[]
            {
                new { itemId = "subscription", description = request.Description, price = request.Amount, quantity = 1 }
            },
            returnUrl = _config["Fawry:ReturnUrl"],
            signature
        };

        var response = await client.PostAsJsonAsync("/ECommerceWeb/Fawry/payments/charge", body);
        response.EnsureSuccessStatusCode();
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());

        var referenceNumber = doc.RootElement.TryGetProperty("referenceNumber", out var refProp)
            ? refProp.GetString() ?? merchantRefNum
            : merchantRefNum;

        var baseUrl = _config["Fawry:BaseUrl"]!.TrimEnd('/');

        return new PaymentInitiationResult
        {
            RedirectUrl = $"{baseUrl}/ECommerceWeb/Fawry/payments/charge?merchantCode={merchantCode}&merchantRefNum={merchantRefNum}",
            GatewayOrderId = referenceNumber,
            GatewayTransactionId = referenceNumber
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
        // Fawry signs: fawryRefNumber + merchantRefNum + paymentAmount + orderAmount + orderStatus + paymentMethod + paymentRefrenceNumber + securityKey
        var securityKey = _config["Fawry:SecurityKey"] ?? "";
        using var doc = JsonDocument.Parse(payload);
        var root = doc.RootElement;

        var fawryRefNumber = root.TryGetProperty("fawryRefNumber", out var f) ? f.GetString() ?? "" : "";
        var merchantRefNum = root.TryGetProperty("merchantRefNumber", out var m) ? m.GetString() ?? "" : "";
        var paymentAmount = root.TryGetProperty("paymentAmount", out var pa) ? pa.ToString() : "";
        var orderAmount = root.TryGetProperty("orderAmount", out var oa) ? oa.ToString() : "";
        var orderStatus = root.TryGetProperty("orderStatus", out var os) ? os.GetString() ?? "" : "";
        var paymentMethod = root.TryGetProperty("paymentMethod", out var pm) ? pm.GetString() ?? "" : "";
        var paymentRefNumber = root.TryGetProperty("paymentRefrenceNumber", out var pr) ? pr.GetString() ?? "" : "";

        var signatureRaw = $"{fawryRefNumber}{merchantRefNum}{paymentAmount}{orderAmount}{orderStatus}{paymentMethod}{paymentRefNumber}{securityKey}";
        var computed = ComputeSha256(signatureRaw);
        return Task.FromResult(computed == signature);
    }

    public Task<WebhookEvent> ParseWebhookAsync(string payload)
    {
        using var doc = JsonDocument.Parse(payload);
        var root = doc.RootElement;

        var status = root.TryGetProperty("orderStatus", out var statusProp)
            ? statusProp.GetString() : "";

        var webhookEvent = new WebhookEvent
        {
            GatewayTransactionId = root.TryGetProperty("referenceNumber", out var refProp)
                ? refProp.GetString() ?? "" : "",
            Amount = root.TryGetProperty("paymentAmount", out var amountProp) ? amountProp.GetDecimal() : null,
            Currency = "EGP",
            Type = status switch
            {
                "PAID" => "payment_success",
                "EXPIRED" or "FAILED" => "payment_failed",
                "REFUNDED" => "subscription_cancelled",
                _ => status ?? "unknown"
            }
        };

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

    private static string ComputeSha256(string input)
    {
        var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(input));
        return Convert.ToHexString(bytes).ToLower();
    }
}
