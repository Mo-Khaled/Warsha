namespace Warsha.API.Application.Exceptions;

public static class ApiErrorCodes
{
    public const string PhoneAlreadyExists = "PHONE_ALREADY_EXISTS";
    public const string EmailAlreadyExists = "EMAIL_ALREADY_EXISTS";
    public const string AccountDisabled = "ACCOUNT_DISABLED";
    public const string ContactInfoNotAllowed = "CONTACT_INFO_NOT_ALLOWED";
    public const string JobPriceRequired = "JOB_PRICE_REQUIRED";
    public const string InvalidGoogleToken = "INVALID_GOOGLE_TOKEN";
    public const string GoogleSignInUnavailable = "GOOGLE_SIGN_IN_UNAVAILABLE";
    public const string GoogleSignInNotForAdmins = "GOOGLE_SIGN_IN_NOT_FOR_ADMINS";
    public const string AiDailyLimitReached = "AI_DAILY_LIMIT_REACHED";
    public const string AiQuotaLockUnavailable = "AI_QUOTA_LOCK_UNAVAILABLE";
}
