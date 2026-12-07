using System.Globalization;
using Warsha.API.Application.Exceptions;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Application.Common;

/// <summary>
/// When a customer may book: from now (Cairo time) up to <see cref="WindowDays"/>
/// days ahead, and inside the workshop's published hours for that day.
/// </summary>
public static class BookingTimeRules
{
    public const int WindowDays = 90;

    private static readonly TimeZoneInfo Cairo = FindCairo();

    private static TimeZoneInfo FindCairo()
    {
        foreach (var id in new[] { "Africa/Cairo", "Egypt Standard Time" })
        {
            try { return TimeZoneInfo.FindSystemTimeZoneById(id); }
            catch (TimeZoneNotFoundException) { }
            catch (InvalidTimeZoneException) { }
        }
        return TimeZoneInfo.CreateCustomTimeZone("Cairo", TimeSpan.FromHours(2), "Cairo", "Cairo");
    }

    public static DateTime CairoNow(DateTime utcNow) => TimeZoneInfo.ConvertTimeFromUtc(utcNow, Cairo);

    /// <summary>
    /// Stored hours use the client's day index (0 = Monday) cast to DayOfWeek,
    /// so a calendar date's row is the one whose raw value is (DayOfWeek + 6) % 7.
    /// </summary>
    public static int ClientDayIndex(DateOnly date) => ((int)date.DayOfWeek + 6) % 7;

    /// <summary>Parses and checks the requested slot; throws a 400 with a stable code when it can't be booked.</summary>
    public static (DateOnly Date, TimeOnly Time) Validate(
        string bookingDate, string bookingTime, IEnumerable<WorkshopWorkingHours> hours, DateTime utcNow)
    {
        if (!DateOnly.TryParseExact(bookingDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var date) ||
            !TimeOnly.TryParse(bookingTime, CultureInfo.InvariantCulture, out var time))
            throw new ApiException(400, ApiErrorCodes.BookingTimeInvalid, "Pick a valid date and time.");

        var now = CairoNow(utcNow);
        var today = DateOnly.FromDateTime(now);
        if (date < today || (date == today && time <= TimeOnly.FromDateTime(now)))
            throw new ApiException(400, ApiErrorCodes.BookingInPast, "That time has already passed. Pick a later one.");
        if (date > today.AddDays(WindowDays))
            throw new ApiException(400, ApiErrorCodes.BookingTooFarAhead, $"Bookings can be made up to {WindowDays} days ahead.");

        var day = hours.FirstOrDefault(h => (int)h.DayOfWeek == ClientDayIndex(date));
        if (day == null) return (date, time); // no published hours for that day: any time
        if (day.IsClosed)
            throw new ApiException(400, ApiErrorCodes.WorkshopClosedThatDay, "The workshop is closed that day.");
        if (day.OpenTime is { } open && day.CloseTime is { } close && close > open && (time < open || time >= close))
            throw new ApiException(400, ApiErrorCodes.OutsideWorkingHours,
                $"The workshop is open {open:HH\\:mm}–{close:HH\\:mm} that day.");
        return (date, time);
    }
}
