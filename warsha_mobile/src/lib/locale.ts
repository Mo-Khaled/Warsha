/**
 * Ports of warsha_app/lib/core/localization/arabic_digits.dart and display_name.dart.
 */
import i18n from '@/i18n';

const EASTERN_ARABIC_DIGITS = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/** Western digits -> Eastern Arabic-Indic numerals when the app is in Arabic. */
export function localizeDigits(text: string | number, lang: string = i18n.language): string {
  const s = String(text);
  if (lang !== 'ar') return s;
  return s.replace(/[0-9]/g, (d) => EASTERN_ARABIC_DIGITS[Number(d)]!);
}

/** Arabic-Indic (٠-٩) and Persian (۰-۹) digits as 0-9, so typed numbers parse. */
export function latinDigits(text: string): string {
  return text.replace(/[\u0660-\u0669\u06F0-\u06F9]/g, (d) => String(d.charCodeAt(0) & 0xf));
}

/**
 * `nameAr` when the app is in Arabic and it's set, otherwise `fullName`.
 * Names can't be auto-translated, so this only shows what the user typed.
 */
export function displayName(
  fullName: string | null | undefined,
  nameAr: string | null | undefined,
  lang: string = i18n.language,
): string {
  if (lang === 'ar' && nameAr) return nameAr;
  return fullName ?? '';
}
