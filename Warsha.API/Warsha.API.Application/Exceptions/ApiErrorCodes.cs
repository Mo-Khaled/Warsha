namespace Warsha.API.Application.Exceptions;

public static class ApiErrorCodes
{
    public const string PhoneAlreadyExists = "PHONE_ALREADY_EXISTS";
    public const string EmailAlreadyExists = "EMAIL_ALREADY_EXISTS";
    public const string AccountDisabled = "ACCOUNT_DISABLED";
    public const string AiDailyLimitReached = "AI_DAILY_LIMIT_REACHED";
    public const string AiQuotaLockUnavailable = "AI_QUOTA_LOCK_UNAVAILABLE";
}
