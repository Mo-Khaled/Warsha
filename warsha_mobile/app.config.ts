/**
 * Dynamic layer over app.json. Google sign-in's config plugin is added only
 * when a Google iOS client ID is set (EXPO_PUBLIC_GOOGLE_IOS_CLIENT_ID, e.g.
 * in .env or an EAS environment variable): without one it would look for
 * Firebase files and fail the build.
 */
import type { ConfigContext, ExpoConfig } from 'expo/config';

export default ({ config }: ConfigContext): ExpoConfig => {
  const iosClientId = process.env.EXPO_PUBLIC_GOOGLE_IOS_CLIENT_ID?.trim();
  const plugins = [...(config.plugins ?? [])];
  if (iosClientId) {
    // The iOS URL scheme is the client ID reversed: com.googleusercontent.apps.<id>.
    const id = iosClientId.replace(/\.apps\.googleusercontent\.com$/, '');
    plugins.push(['@react-native-google-signin/google-signin', { iosUrlScheme: `com.googleusercontent.apps.${id}` }]);
  }
  return { ...config, name: config.name ?? 'Warsha', slug: config.slug ?? 'warsha', plugins };
};
