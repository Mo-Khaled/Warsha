using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Subscription;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Infrastructure.Services;

public class FeatureGateService : IFeatureGateService
{
    private readonly WarshaDbContext _context;
    private readonly ICacheService _cache;

    public FeatureGateService(WarshaDbContext context, ICacheService cache)
    {
        _context = context;
        _cache = cache;
    }

    public async Task<bool> CanUseAiChatAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        if (plan is null) return await IsUnderDailyAiLimit(userId, 5);
        if (plan.MaxAiMessagesPerDay == int.MaxValue) return true;
        return await IsUnderDailyAiLimit(userId, plan.MaxAiMessagesPerDay);
    }

    public async Task<int> GetRemainingAiMessagesAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        var limit = plan?.MaxAiMessagesPerDay ?? 5;
        if (limit == int.MaxValue) return int.MaxValue;

        var today = DateTime.UtcNow.Date;
        var used = await _context.AiMessages
            .CountAsync(m => m.Conversation.UserId == userId
                && m.Role == AiMessageRole.USER
                && !m.HandledLocally
                && m.CreatedAt >= today);

        return Math.Max(0, limit - used);
    }

    public async Task<bool> CanUploadPhotosAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        return plan?.AllowPhotoUpload ?? false;
    }

    public async Task<bool> HasPriorityListingAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        return plan?.AllowPriorityListing ?? false;
    }

    public async Task<bool> HasAdvancedAnalyticsAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        return plan?.AllowAdvancedAnalytics ?? false;
    }

    public async Task<bool> CanAddVehicleAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        var maxVehicles = plan?.MaxVehicles ?? 1;
        if (maxVehicles == int.MaxValue) return true;

        var currentCount = await _context.Vehicles
            .IgnoreQueryFilters()
            .CountAsync(v => v.OwnerId == userId);

        return currentCount < maxVehicles;
    }

    public async Task<bool> CanAcceptBookingAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        var maxBookings = plan?.MaxActiveBookings ?? 10;
        if (maxBookings == int.MaxValue) return true;

        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == userId);
        if (workshop is null) return false;

        // Only bookings the workshop accepted count. Counting requests too
        // would let anyone fill a free workshop's quota with requests and
        // stop it from accepting real customers.
        var activeCount = await _context.Bookings
            .CountAsync(b => b.WorkshopId == workshop.Id && b.Status == BookingStatus.CONFIRMED);

        return activeCount < maxBookings;
    }

    public async Task<bool> CanExportDataAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        return plan?.AllowDataExport ?? false;
    }

    public async Task<bool> HasFeaturedBadgeAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        return plan?.AllowFeaturedBadge ?? false;
    }

    public async Task<FeatureAccessDto> GetAllFeaturesAsync(Guid userId)
    {
        var plan = await GetActivePlanAsync(userId);
        var isPremium = plan is not null;
        var maxVehicles = plan?.MaxVehicles ?? 1;
        var maxBookings = plan?.MaxActiveBookings ?? 10;

        return new FeatureAccessDto
        {
            Tier = isPremium ? "PREMIUM" : "FREE",
            CanUseAiChat = await CanUseAiChatAsync(userId),
            RemainingAiMessages = await GetRemainingAiMessagesAsync(userId),
            CanUploadPhotos = plan?.AllowPhotoUpload ?? false,
            HasPriorityListing = plan?.AllowPriorityListing ?? false,
            HasAdvancedAnalytics = plan?.AllowAdvancedAnalytics ?? false,
            CanAddVehicle = await CanAddVehicleAsync(userId),
            MaxVehicles = maxVehicles,
            CanAcceptBooking = await CanAcceptBookingAsync(userId),
            MaxActiveBookings = maxBookings,
            CanExportData = plan?.AllowDataExport ?? false,
            HasFeaturedBadge = plan?.AllowFeaturedBadge ?? false
        };
    }

    private async Task<SubscriptionPlan?> GetActivePlanAsync(Guid userId)
    {
        var cacheKey = $"subscription:features:{userId}";
        return await _cache.GetOrSetAsync(cacheKey, async () =>
        {
            var subscription = await _context.UserSubscriptions
                .IgnoreQueryFilters()
                .Include(s => s.Plan)
                .FirstOrDefaultAsync(s => s.UserId == userId
                    && s.Status == SubscriptionStatus.ACTIVE
                    && s.EndDate > DateTime.UtcNow);

            return subscription?.Plan;
        }, TimeSpan.FromMinutes(5));
    }

    private async Task<bool> IsUnderDailyAiLimit(Guid userId, int limit)
    {
        var today = DateTime.UtcNow.Date;
        var dailyCount = await _context.AiMessages
            .CountAsync(m => m.Conversation.UserId == userId
                && m.Role == AiMessageRole.USER
                && !m.HandledLocally
                && m.CreatedAt >= today);

        return dailyCount < limit;
    }
}
