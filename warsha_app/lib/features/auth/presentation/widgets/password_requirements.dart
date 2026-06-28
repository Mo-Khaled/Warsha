import 'package:flutter/material.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class PasswordRules {
  static final specialCharacter = RegExp(r'[@$!%*?&#]');

  static bool hasMinLength(String value) => value.length >= 8;
  static bool hasUppercase(String value) => value.contains(RegExp(r'[A-Z]'));
  static bool hasLowercase(String value) => value.contains(RegExp(r'[a-z]'));
  static bool hasDigit(String value) => value.contains(RegExp(r'\d'));
  static bool hasSpecial(String value) => value.contains(specialCharacter);

  static bool isValid(String value) =>
      hasMinLength(value.trim()) &&
      hasUppercase(value.trim()) &&
      hasLowercase(value.trim()) &&
      hasDigit(value.trim()) &&
      hasSpecial(value.trim()) &&
      value.trim().isNotEmpty;

  static String? validate(String? value, S l10n) {
    final password = value ?? '';
    final trimmed = password.trim();
    if (password.isEmpty) return l10n.required;
    if (trimmed.isEmpty) return l10n.passwordCannotBeSpaces;
    if (!hasMinLength(trimmed)) return l10n.passwordRequirementLength;
    if (!hasUppercase(trimmed)) return l10n.passwordRequirementUppercase;
    if (!hasLowercase(trimmed)) return l10n.passwordRequirementLowercase;
    if (!hasDigit(trimmed)) return l10n.passwordRequirementNumber;
    if (!hasSpecial(trimmed)) return l10n.passwordRequirementSpecial;
    return null;
  }

  static int score(String value) {
    return [
      hasMinLength(value),
      hasUppercase(value),
      hasLowercase(value),
      hasDigit(value),
      hasSpecial(value),
    ].where((met) => met).length;
  }
}

class PasswordRequirements extends StatelessWidget {
  final String password;

  const PasswordRequirements({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final displayPassword = password.trim();
    final score = PasswordRules.score(displayPassword);
    final strength = _strength(score, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: score / 5,
            minHeight: 6,
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation(strength.color),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          strength.label,
          style: TextStyle(
            color: strength.color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        _RequirementRow(
          met: PasswordRules.hasMinLength(displayPassword),
          label: l10n.passwordRequirementLength,
        ),
        _RequirementRow(
          met: PasswordRules.hasUppercase(displayPassword),
          label: l10n.passwordRequirementUppercase,
        ),
        _RequirementRow(
          met: PasswordRules.hasLowercase(displayPassword),
          label: l10n.passwordRequirementLowercase,
        ),
        _RequirementRow(
          met: PasswordRules.hasDigit(displayPassword),
          label: l10n.passwordRequirementNumber,
        ),
        _RequirementRow(
          met: PasswordRules.hasSpecial(displayPassword),
          label: l10n.passwordRequirementSpecial,
        ),
      ],
    );
  }

  _PasswordStrength _strength(int score, S l10n) {
    if (score <= 1) {
      return _PasswordStrength(l10n.passwordStrengthVeryWeak, Colors.red);
    }
    if (score == 2) {
      return _PasswordStrength(l10n.passwordStrengthWeak, Colors.orange);
    }
    if (score == 3) {
      return _PasswordStrength(l10n.passwordStrengthFair, Colors.amber);
    }
    if (score == 4) {
      return _PasswordStrength(l10n.passwordStrengthGood, Colors.lightGreen);
    }
    return _PasswordStrength(l10n.passwordStrengthStrong, AppColors.success);
  }
}

class _RequirementRow extends StatelessWidget {
  final bool met;
  final String label;

  const _RequirementRow({required this.met, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: met ? AppColors.success : const Color(0xFF9CA3AF),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: met ? AppColors.success : const Color(0xFF6B7280),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordStrength {
  final String label;
  final Color color;

  const _PasswordStrength(this.label, this.color);
}
