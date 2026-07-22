/// Stable error codes returned by the backend in the `code` field of a
/// structured error response (e.g. `{ "code": "PHONE_ALREADY_EXISTS", ... }`).
///
/// These MUST match the server values exactly â€” see
/// `Warsha.API.Application/Exceptions/ApiErrorCodes.cs`.
abstract final class AuthErrorCodes {
  static const String phoneAlreadyExists = 'PHONE_ALREADY_EXISTS';
  static const String emailAlreadyExists = 'EMAIL_ALREADY_EXISTS';
  static const String accountDisabled = 'ACCOUNT_DISABLED';
}

/// Stable error codes for the AI chat feature — see `AiErrorCodes` in
/// `Warsha.API.Application/Exceptions/ApiErrorCodes.cs`.
abstract final class AiErrorCodes {
  static const String dailyLimitReached = 'AI_DAILY_LIMIT_REACHED';
}
