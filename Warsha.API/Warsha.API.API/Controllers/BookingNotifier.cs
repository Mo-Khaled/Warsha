using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

/// <summary>
/// In-app notifications for the booking and job lifecycle, so the workshop
/// hears about a new request and the customer hears back without having to
/// keep reopening the app. Text is Arabic (the app's default); the app shows
/// its own translation per <see cref="Notification.EventKey"/> in other
/// languages and opens the booking in <see cref="Notification.ReferenceId"/>.
/// Added to the context only: the caller's SaveChanges stores them.
/// </summary>
public static class BookingNotifier
{
    public const string BookingNew = "booking_new";
    public const string BookingConfirmed = "booking_confirmed";
    public const string BookingRejected = "booking_rejected";
    public const string BookingCancelled = "booking_cancelled";
    public const string JobStarted = "job_started";
    public const string JobCompleted = "job_completed";
    public const string JobCancelled = "job_cancelled";

    public static void Notify(WarshaDbContext context, Guid userId, string eventKey, Guid bookingId, string title, string message)
    {
        context.Notifications.Add(new Notification
        {
            UserId = userId,
            Type = NotificationType.BOOKING,
            Title = Truncate(title, 200),
            Message = Truncate(message, 1000),
            EventKey = eventKey,
            ReferenceId = bookingId,
        });
    }

    public static string When(Booking b) => $"{b.BookingDate:yyyy-MM-dd} {b.BookingTime:HH:mm}";

    private static string Truncate(string s, int max) => s.Length <= max ? s : s[..max];
}
