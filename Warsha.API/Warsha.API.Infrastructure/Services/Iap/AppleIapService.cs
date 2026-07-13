using System.Net.Http.Json;
using System.Text.Json.Serialization;
using Microsoft.Extensions.Configuration;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Services.Iap;

public class AppleIapService : IIapVerificationService
{
    private const string ProductionUrl = "https://buy.itunes.apple.com/verifyReceipt";
    private const string SandboxUrl = "https://sandbox.itunes.apple.com/verifyReceipt";

    // Apple returns this status when a sandbox receipt is sent to the
    // production endpoint — retry against sandbox instead of failing.
    private const int SandboxReceiptStatus = 21007;

    private readonly IHttpClientFactory _httpClientFactory;
    private readonly IConfiguration _config;

    public AppleIapService(IHttpClientFactory httpClientFactory, IConfiguration config)
    {
        _httpClientFactory = httpClientFactory;
        _config = config;
    }

    public PaymentGateway Platform => PaymentGateway.APPLE;

    public async Task<IapVerificationResult> VerifyAsync(string purchaseToken)
    {
        var response = await CallVerifyReceiptAsync(purchaseToken, ProductionUrl);
        if (response.Status == SandboxReceiptStatus)
            response = await CallVerifyReceiptAsync(purchaseToken, SandboxUrl);

        if (response.Status != 0)
            return new IapVerificationResult { Success = false, FailureReason = $"Apple verifyReceipt returned status {response.Status}." };

        var latestReceipt = response.LatestReceiptInfo?
            .OrderByDescending(r => r.ExpiresDateMs)
            .FirstOrDefault();

        if (latestReceipt is null)
            return new IapVerificationResult { Success = false, FailureReason = "Apple response had no receipt info." };

        return new IapVerificationResult
        {
            Success = true,
            TransactionId = latestReceipt.OriginalTransactionId,
            VerifiedProductId = latestReceipt.ProductId,
            ExpiresAt = DateTimeOffset.FromUnixTimeMilliseconds(long.Parse(latestReceipt.ExpiresDateMs)).UtcDateTime
        };
    }

    private async Task<AppleVerifyReceiptResponse> CallVerifyReceiptAsync(string receiptData, string url)
    {
        var client = _httpClientFactory.CreateClient("AppleIAP");
        var response = await client.PostAsJsonAsync(url, new
        {
            receipt_data = receiptData,
            password = _config["AppleIAP:SharedSecret"],
            exclude_old_transactions = true
        });
        response.EnsureSuccessStatusCode();

        return await response.Content.ReadFromJsonAsync<AppleVerifyReceiptResponse>()
            ?? new AppleVerifyReceiptResponse { Status = -1 };
    }

    private class AppleVerifyReceiptResponse
    {
        [JsonPropertyName("status")]
        public int Status { get; set; }

        [JsonPropertyName("latest_receipt_info")]
        public List<AppleLatestReceiptInfo>? LatestReceiptInfo { get; set; }
    }

    private class AppleLatestReceiptInfo
    {
        [JsonPropertyName("original_transaction_id")]
        public string OriginalTransactionId { get; set; } = string.Empty;

        [JsonPropertyName("product_id")]
        public string ProductId { get; set; } = string.Empty;

        [JsonPropertyName("expires_date_ms")]
        public string ExpiresDateMs { get; set; } = "0";
    }
}
