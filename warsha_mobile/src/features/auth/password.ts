/**
 * Password rules. Port of PasswordRules in
 * warsha_app/lib/features/auth/presentation/widgets/password_requirements.dart;
 * they match the backend's RegisterRequest pattern.
 */
import type { TFunction } from 'i18next';

const SPECIAL = /[@$!%*?&#]/;

export const passwordRules = {
  hasMinLength: (v: string) => v.length >= 8,
  hasUppercase: (v: string) => /[A-Z]/.test(v),
  hasLowercase: (v: string) => /[a-z]/.test(v),
  hasDigit: (v: string) => /\d/.test(v),
  hasSpecial: (v: string) => SPECIAL.test(v),
};

export function passwordScore(v: string): number {
  return Object.values(passwordRules).filter((rule) => rule(v)).length;
}

/** Returns an error message, or undefined when the password is valid. */
export function validatePassword(value: string, t: TFunction): string | undefined {
  const trimmed = value.trim();
  if (!value) return t('required');
  if (!trimmed) return t('passwordCannotBeSpaces');
  if (!passwordRules.hasMinLength(trimmed)) return t('passwordRequirementLength');
  if (!passwordRules.hasUppercase(trimmed)) return t('passwordRequirementUppercase');
  if (!passwordRules.hasLowercase(trimmed)) return t('passwordRequirementLowercase');
  if (!passwordRules.hasDigit(trimmed)) return t('passwordRequirementNumber');
  if (!passwordRules.hasSpecial(trimmed)) return t('passwordRequirementSpecial');
  return undefined;
}

/** Egyptian mobile check from register_screen.dart: 01[0125] + 8 digits, optional +20. */
export function normalizePhone(v: string): string {
  return v.trim().replace(/[\s\-+()]/g, '');
}

export function isValidEgyptianMobile(v: string): boolean {
  const digits = normalizePhone(v);
  // Flutter only stripped "20", so the standard "+20 10xxxxxxxx" form failed;
  // accept it with or without the trunk 0.
  const local = digits.startsWith('20') ? digits.slice(2).replace(/^(?=1)/, '0') : digits;
  return /^01[0125]\d{8}$/.test(local);
}

export type AuthErrorTarget = 'email' | 'password' | 'generic';

/**
 * Which login field an error message belongs to.
 * Port of ParseAuthErrorUseCase (string matching on the backend message).
 */
export function authErrorTarget(message: string): AuthErrorTarget {
  const lower = message.toLowerCase();
  const mentionsEmail = ['email', 'account', 'not found', 'user'].some((w) => lower.includes(w));
  const mentionsPassword = ['password', 'credentials', 'incorrect'].some((w) => lower.includes(w));
  if (mentionsPassword && !mentionsEmail) return 'password';
  if (mentionsEmail || lower.includes('invalid')) return 'email';
  return 'generic';
}
