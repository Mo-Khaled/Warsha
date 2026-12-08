namespace Warsha.API.Application.Exceptions;

public static class ApiErrorCodes
{
    public const string PhoneAlreadyExists = "PHONE_ALREADY_EXISTS";
    public const string EmailAlreadyExists = "EMAIL_ALREADY_EXISTS";
    public const string AccountDisabled = "ACCOUNT_DISABLED";
    public const string ContactInfoNotAllowed = "CONTACT_INFO_NOT_ALLOWED";
    public const string JobPriceRequired = "JOB_PRICE_REQUIRED";
    public const string BookingTimeInvalid = "BOOKING_TIME_INVALID";
    public const string BookingInPast = "BOOKING_IN_PAST";
    public const string BookingTooFarAhead = "BOOKING_TOO_FAR_AHEAD";
    public const string WorkshopClosedThatDay = "WORKSHOP_CLOSED_THAT_DAY";
    public const string OutsideWorkingHours = "OUTSIDE_WORKING_HOURS";
    public const string ServiceNotOffered = "SERVICE_NOT_OFFERED";
    public const string MapsLinkInvalid = "MAPS_LINK_INVALID";
    public const string TooManyPendingBookings = "TOO_MANY_PENDING_BOOKINGS";
    public const string DuplicatePendingBooking = "DUPLICATE_PENDING_BOOKING";
    public const string BookingCannotCancel = "BOOKING_CANNOT_CANCEL";
    public const string BookingLimitReached = "BOOKING_LIMIT_REACHED";
    public const string ReviewNotAllowedYet = "REVIEW_NOT_ALLOWED_YET";
    public const string PromotionLimitReached = "PROMOTION_LIMIT_REACHED";
    public const string InvalidGoogleToken = "INVALID_GOOGLE_TOKEN";
    public const string GoogleSignInUnavailable = "GOOGLE_SIGN_IN_UNAVAILABLE";
    public const string GoogleSignInNotForAdmins = "GOOGLE_SIGN_IN_NOT_FOR_ADMINS";
    public const string AiDailyLimitReached = "AI_DAILY_LIMIT_REACHED";
    public const string AiQuotaLockUnavailable = "AI_QUOTA_LOCK_UNAVAILABLE";
}
