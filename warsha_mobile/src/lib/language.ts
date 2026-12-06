/**
 * Switching language. Port of WarshaLocaleScope.setLocale.
 *
 * Flutter flips text direction instantly. React Native fixes the layout
 * direction at start-up, so moving between Arabic (RTL) and English (LTR)
 * needs one reload: we save the choice, force the direction and restart.
 */
import { I18nManager, Platform } from 'react-native';
import { isRunningInExpoGo, reloadAppAsync } from 'expo';
import i18n, { isRtlLanguage, type Language } from '@/i18n';
import { prefs, PrefKey } from '@/lib/storage';

async function reloadApp() {
  // Not DevSettings.reload(): in Expo Go 58 on iOS it comes back without any
  // Expo native modules (expo/expo#52146).
  await reloadAppAsync('Layout direction changed');
}

/** Make the native direction match `lang`. Returns true if a reload was started. */
export async function syncLayoutDirection(lang: string = i18n.language): Promise<boolean> {
  if (Platform.OS === 'web') return false;
  const rtl = isRtlLanguage(lang);
  const target = rtl ? 'rtl' : 'ltr';
  if (I18nManager.isRTL === rtl) {
    prefs.remove(PrefKey.directionReloadTarget);
    return false;
  }
  // Already reloaded for this direction and it still didn't apply (Expo Go
  // doesn't keep forceRTL across reloads): carry on rather than loop forever.
  if (prefs.get(PrefKey.directionReloadTarget) === target) {
    prefs.remove(PrefKey.directionReloadTarget);
    return false;
  }
  prefs.set(PrefKey.directionReloadTarget, target);
  I18nManager.allowRTL(rtl);
  I18nManager.forceRTL(rtl);
  // Reloading in place is unreliable in Expo Go, so there the new direction
  // waits for the next time the app is opened.
  if (isRunningInExpoGo()) return false;
  await reloadApp();
  return true;
}

export async function setLanguage(lang: Language, opts: { markSelected?: boolean } = {}) {
  prefs.set(PrefKey.locale, lang);
  if (opts.markSelected !== false) prefs.setBool(PrefKey.languageSelected, true);
  await i18n.changeLanguage(lang);
  await syncLayoutDirection(lang);
}

/** Flutter treats an explicitly saved locale as "language already chosen". */
export const hasSelectedLanguage = () =>
  prefs.getBool(PrefKey.languageSelected) || prefs.get(PrefKey.locale) != null;
