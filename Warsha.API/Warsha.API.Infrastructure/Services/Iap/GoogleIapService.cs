using Google.Apis.AndroidPublisher.v3;
using Google.Apis.Auth.OAuth2;
using Google.Apis.Services;
using Microsoft.Extensions.Configuration;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Services.Iap;

public class GoogleIapService : IIapVerificationService
{
    private readonly IConfiguration _config;

    public GoogleIapService(IConfiguration config)
    {
        _config = config;
    }

    public PaymentGateway Platform => PaymentGateway.GOOGLE;

    public async Task<IapVerificationResult> VerifyAsync(string purchaseToken)
    {
        var packageName = _config["GooglePlay:PackageName"]
            ?? throw new InvalidOperationException("GooglePlay:PackageName is not configured.");
        var serviceAccountJson = _config["GooglePlay:ServiceAccountJson"];
        if (string.IsNullOrWhiteSpace(serviceAccountJson))
            throw new InvalidOperationException("GooglePlay:ServiceAccountJson is not configured.");

        var credential = GoogleCredential.FromJson(serviceAccountJson)
            .CreateScoped(AndroidPublisherService.Scope.Androidpublisher);

        using var service = new AndroidPublisherService(new BaseClientService.Initializer
        {
            HttpClientInitializer = credential
        });

        var subscription = await service.Purchases.Subscriptionsv2
            .Get(packageName, purchaseToken)
            .ExecuteAsync();

        var lineItem = subscription.LineItems?.FirstOrDefault();
        if (lineItem?.ExpiryTimeDateTimeOffset is null || lineItem.ProductId is null)
            return new IapVerificationResult { Success = false, FailureReason = "Google response had no line item / expiry information." };

        return new IapVerificationResult
        {
            Success = true,
            TransactionId = purchaseToken,
            VerifiedProductId = lineItem.ProductId,
            ExpiresAt = lineItem.ExpiryTimeDateTimeOffset.Value.UtcDateTime
        };
    }
}
