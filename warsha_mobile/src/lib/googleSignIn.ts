/**
 * Native Google sign-in (@react-native-google-signin/google-signin). It needs
 * a development or store build and OAuth client IDs:
 * - EXPO_PUBLIC_GOOGLE_WEB_CLIENT_ID: the "Web application" client; the ID
 *   token is issued for it, so the API must list it in GoogleAuth:ClientIds.
 * - EXPO_PUBLIC_GOOGLE_IOS_CLIENT_ID: the iOS client (also sets the URL scheme
 *   in app.config.ts). Android finds its client by package name and SHA-1.
 * In Expo Go, on web, or without the IDs, the button is not shown.
 */
import { Platform } from 'react-native';
import { isRunningInExpoGo } from 'expo';

const webClientId = process.env.EXPO_PUBLIC_GOOGLE_WEB_CLIENT_ID?.trim();
const iosClientId = process.env.EXPO_PUBLIC_GOOGLE_IOS_CLIENT_ID?.trim();

export const googleSignInAvailable =
  Platform.OS !== 'web' && !isRunningInExpoGo() && !!webClientId && (Platform.OS !== 'ios' || !!iosClientId);

let configured = false;

/** Shows Google's account picker. Resolves to the ID token, or null if the user cancelled. */
export async function googleIdToken(): Promise<string | null> {
  // Loaded lazily: the native module does not exist in Expo Go.
  const { GoogleSignin, isSuccessResponse, isErrorWithCode, statusCodes } = await import('@react-native-google-signin/google-signin');
  if (!configured) {
    GoogleSignin.configure({ webClientId, iosClientId });
    configured = true;
  }
  try {
    if (Platform.OS === 'android') await GoogleSignin.hasPlayServices({ showPlayServicesUpdateDialog: true });
    // Always offer the account picker rather than reusing the last account.
    await GoogleSignin.signOut().catch(() => undefined);
    const res = await GoogleSignin.signIn();
    if (!isSuccessResponse(res)) return null;
    if (!res.data.idToken) throw new Error('Google returned no ID token');
    return res.data.idToken;
  } catch (e) {
    if (isErrorWithCode(e) && (e.code === statusCodes.SIGN_IN_CANCELLED || e.code === statusCodes.IN_PROGRESS)) return null;
    throw e;
  }
}
