/**
 * i18next setup. Strings come from src/i18n/locales/*.json, generated from the
 * Flutter ARB files by scripts/arb-to-json.mjs (npm run i18n:sync).
 *
 * Arabic is the default, as in the Flutter app. The chosen language is saved
 * under the same `locale` pref key.
 */
import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';
import { I18nManager } from 'react-native';
import { prefs, PrefKey } from '@/lib/storage';
import ar from './locales/ar.json';
import en from './locales/en.json';
import { extraAr, extraEn } from './extra';

export const SUPPORTED_LANGUAGES = ['ar', 'en'] as const;
export type Language = (typeof SUPPORTED_LANGUAGES)[number];
export const DEFAULT_LANGUAGE: Language = 'ar';

export const isRtlLanguage = (lang: string) => lang === 'ar';

export function savedLanguage(): Language {
  const saved = prefs.get(PrefKey.locale);
  return saved === 'en' || saved === 'ar' ? saved : DEFAULT_LANGUAGE;
}

void i18n.use(initReactI18next).init({
  resources: {
    ar: { translation: { ...ar, ...extraAr } },
    en: { translation: { ...en, ...extraEn } },
  },
  lng: savedLanguage(),
  fallbackLng: 'en',
  interpolation: { escapeValue: false },
  returnNull: false,
});

/** Layout direction expected for the current language. */
export const expectedRtl = () => isRtlLanguage(i18n.language);

/** True when the native layout direction doesn't match the language yet. */
export const needsDirectionReload = () => I18nManager.isRTL !== expectedRtl();

export default i18n;
