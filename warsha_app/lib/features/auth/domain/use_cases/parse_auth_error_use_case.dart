/// Classifies a raw auth error message into one of three targets so the UI
/// can route the error to the correct field (email field, password field, or
/// a generic snack-bar) without embedding string-matching logic in the BLoC.
enum AuthErrorTarget { email, password, generic }

class ParseAuthErrorResult {
  final AuthErrorTarget target;
  final String message;
  const ParseAuthErrorResult({required this.target, required this.message});
}

class ParseAuthErrorUseCase {
  const ParseAuthErrorUseCase();

  ParseAuthErrorResult call(String rawMessage) {
    final lower = rawMessage.toLowerCase();

    final mentionsEmail = lower.contains('email') ||
        lower.contains('account') ||
        lower.contains('not found') ||
        lower.contains('user');

    final mentionsPassword = lower.contains('password') ||
        lower.contains('credentials') ||
        lower.contains('incorrect');

    if (mentionsPassword && !mentionsEmail) {
      return ParseAuthErrorResult(
        target: AuthErrorTarget.password,
        message: rawMessage,
      );
    }

    if (mentionsEmail || lower.contains('invalid')) {
      final display =
          (lower.contains('invalid') && lower.contains('password'))
              ? 'No account found with this email address.'
              : rawMessage;
      return ParseAuthErrorResult(
        target: AuthErrorTarget.email,
        message: display,
      );
    }

    return ParseAuthErrorResult(
      target: AuthErrorTarget.generic,
      message: rawMessage,
    );
  }
}
