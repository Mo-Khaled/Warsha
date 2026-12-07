using Warsha.API.Application.Common;
using Warsha.API.Application.Exceptions;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Tests;

public class BookingTimeRulesTests
{
    // Monday 7 Dec 2026, 10:00 UTC = 12:00 in Cairo (UTC+2 in winter).
    private static readonly DateTime Now = new(2026, 12, 7, 10, 0, 0, DateTimeKind.Utc);

    // Client day index 0 = Monday, stored as a raw cast.
    private static readonly WorkshopWorkingHours[] Hours =
    {
        new() { DayOfWeek = (DayOfWeek)0, OpenTime = new TimeOnly(9, 0), CloseTime = new TimeOnly(17, 0) },
        new() { DayOfWeek = (DayOfWeek)4, IsClosed = true }, // Friday
    };

    private static string CodeOf(string date, string time) =>
        Assert.Throws<ApiException>(() => BookingTimeRules.Validate(date, time, Hours, Now)).Code;

    [Fact]
    public void AcceptsAnOpenSlotLaterToday()
    {
        var (date, time) = BookingTimeRules.Validate("2026-12-07", "16:30", Hours, Now);
        Assert.Equal(new DateOnly(2026, 12, 7), date);
        Assert.Equal(new TimeOnly(16, 30), time);
    }

    [Fact]
    public void UsesCairoTimeForToday() =>
        // 11:30 is past in Cairo (12:00) even though it's only 10:00 UTC.
        Assert.Equal(ApiErrorCodes.BookingInPast, CodeOf("2026-12-07", "11:30"));

    [Fact]
    public void RejectsPastFarAndMalformed()
    {
        Assert.Equal(ApiErrorCodes.BookingInPast, CodeOf("2026-12-06", "10:00"));
        Assert.Equal(ApiErrorCodes.BookingTooFarAhead, CodeOf("2027-06-01", "10:00"));
        Assert.Equal(ApiErrorCodes.BookingTimeInvalid, CodeOf("07/12/2026", "10:00"));
    }

    [Fact]
    public void FollowsTheWorkshopsWeek()
    {
        Assert.Equal(ApiErrorCodes.OutsideWorkingHours, CodeOf("2026-12-14", "08:30")); // Monday, before opening
        Assert.Equal(ApiErrorCodes.OutsideWorkingHours, CodeOf("2026-12-14", "17:00")); // at closing
        Assert.Equal(ApiErrorCodes.WorkshopClosedThatDay, CodeOf("2026-12-11", "10:00")); // Friday
        BookingTimeRules.Validate("2026-12-12", "22:00", Hours, Now); // Saturday: no hours published
    }
}
