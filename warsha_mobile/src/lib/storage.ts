/**
 * Device storage, with the same key names as the Flutter app
 * (warsha_app/lib/core/constants/app_constants.dart).
 *
 * - secure: tokens and session data, in the Keychain / Android Keystore.
 * - prefs: non-secret settings, in expo-sqlite's synchronous key-value store
 *   (Expo's recommended replacement for shared_preferences / AsyncStorage).
 */
import * as SecureStore from 'expo-secure-store';
import Storage from 'expo-sqlite/kv-store';
import type { TokenStore } from '@warsha/api';

export const SecureKey = {
  accessToken: 'access_token',
  refreshToken: 'refresh_token',
  userRole: 'user_role',
  pendingVerificationEmail: 'pending_verification_email',
  pendingOtpPurpose: 'pending_otp_purpose',
  userInfo: 'user_info',
} as const;
type SecureKey = (typeof SecureKey)[keyof typeof SecureKey];

export const PrefKey = {
  locale: 'locale',
  themeMode: 'theme_mode',
  languageSelected: 'language_selected',
  onboardingCompleted: 'onboarding_completed',
  rememberedEmail: 'remembered_email',
  primaryVehicleId: 'primary_vehicle_id',
  locationPromptShown: 'location_prompt_shown',
  /** Direction ("rtl"/"ltr") the last direction reload asked for; stops reload loops. */
  directionReloadTarget: 'direction_reload_target',
} as const;
type PrefKey = (typeof PrefKey)[keyof typeof PrefKey];

export const secure = {
  get: (key: SecureKey) => SecureStore.getItemAsync(key),
  set: (key: SecureKey, value: string) => SecureStore.setItemAsync(key, value),
  remove: (key: SecureKey) => SecureStore.deleteItemAsync(key),
  /** Flutter's SecureStorage.clearAll(): every secure key. */
  clearAll: () => Promise.all(Object.values(SecureKey).map((k) => SecureStore.deleteItemAsync(k))),
};

export const prefs = {
  get: (key: PrefKey): string | null => Storage.getItemSync(key),
  set: (key: PrefKey, value: string) => Storage.setItemSync(key, value),
  remove: (key: PrefKey) => Storage.removeItemSync(key),
  getBool: (key: PrefKey): boolean => Storage.getItemSync(key) === 'true',
  setBool: (key: PrefKey, value: boolean) => Storage.setItemSync(key, String(value)),
};

/** Token storage handed to the shared API client. */
export const tokenStore: TokenStore = {
  getAccessToken: () => secure.get(SecureKey.accessToken),
  getRefreshToken: () => secure.get(SecureKey.refreshToken),
  setTokens: async (access, refresh) => {
    await secure.set(SecureKey.accessToken, access);
    await secure.set(SecureKey.refreshToken, refresh);
  },
  clear: async () => {
    await secure.clearAll();
  },
};
