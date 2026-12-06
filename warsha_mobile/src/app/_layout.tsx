/**
 * Root layout: providers, start-up (fonts, session restore, layout direction,
 * maintenance check) and the role-based route guards that replace the Flutter
 * router's redirect function (warsha_app/lib/core/router/app_router.dart).
 */
import '@/global.css';

import { useEffect, useState } from 'react';
import { Stack, LocaleProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useFonts } from 'expo-font';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { QueryClientProvider } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { getConfig, type PlatformConfigDto } from '@warsha/api';
import { queryClient } from '@/lib/api';
import { isRtlLanguage } from '@/i18n';
import { syncLayoutDirection } from '@/lib/language';
import { useAuthStore, UserRole } from '@/stores/auth';
import { ThemeProvider, useTheme } from '@/theme/ThemeProvider';
import { fontAssets } from '@/theme/fonts';
import { MaintenanceScreen } from '@/features/system/MaintenanceScreen';
import { ConfirmSheetHost, ToastHost } from '@/components/ui';
import { DirectionScope } from '@/components/ui/Icon';

void SplashScreen.preventAutoHideAsync();

export const unstable_settings = { anchor: 'index' };

export default function RootLayout() {
  const [fontsLoaded] = useFonts(fontAssets);
  const [directionReady, setDirectionReady] = useState(false);
  const [config, setConfig] = useState<PlatformConfigDto | null>(null);
  const status = useAuthStore((s) => s.status);
  const { i18n } = useTranslation();

  useEffect(() => {
    // A first launch defaults to Arabic but the native layout starts LTR; fix
    // that before rendering anything (this reloads the app once).
    void syncLayoutDirection().then((reloading) => {
      if (!reloading) setDirectionReady(true);
    });
    void useAuthStore.getState().bootstrap();
    // Like Flutter, an unreachable /Config never blocks the app.
    getConfig()
      .then(setConfig)
      .catch(() => setConfig({ isPlatformActive: true }));
  }, []);

  const ready = fontsLoaded && directionReady && status !== 'initial' && config != null;
  useEffect(() => {
    if (ready) void SplashScreen.hideAsync();
  }, [ready]);

  if (!ready) return null;

  // The native flag (I18nManager) only changes after a reload, and Expo Go
  // never keeps it, so the layout direction is also set from the language here:
  // a style direction mirrors rows, start/end spacing and text alignment the same
  // way, and DirectionScope tells directional icons.
  const rtl = isRtlLanguage(i18n.language);

  return (
    <GestureHandlerRootView style={{ flex: 1, direction: rtl ? 'rtl' : 'ltr' }}>
      <DirectionScope rtl={rtl}>
        <QueryClientProvider client={queryClient}>
          <LocaleProvider direction={rtl ? 'rtl' : 'ltr'}>
            <ThemeProvider>
              {config.isPlatformActive === false ? (
                <MaintenanceScreen
                  message={config.maintenanceMessage}
                  onRetry={() =>
                    getConfig()
                      .then(setConfig)
                      .catch(() => undefined)
                  }
                />
              ) : (
                <RootStack />
              )}
            </ThemeProvider>
          </LocaleProvider>
        </QueryClientProvider>
      </DirectionScope>
    </GestureHandlerRootView>
  );
}

function RootStack() {
  const { scheme } = useTheme();
  const status = useAuthStore((s) => s.status);
  const role = useAuthStore((s) => s.user?.role);
  const signedIn = status === 'authenticated';

  return (
    <>
      <StatusBar style={scheme === 'dark' ? 'light' : 'dark'} />
      <Stack screenOptions={{ headerShown: false, animation: 'fade_from_bottom', animationDuration: 220 }}>
        <Stack.Screen name="index" />

        <Stack.Protected guard={status === 'unauthenticated'}>
          <Stack.Screen name="(auth)" />
        </Stack.Protected>

        <Stack.Protected guard={status === 'otpRequired'}>
          <Stack.Screen name="verify-otp" />
        </Stack.Protected>

        <Stack.Protected guard={signedIn && role === UserRole.Customer}>
          <Stack.Screen name="customer" />
        </Stack.Protected>
        <Stack.Protected guard={signedIn && role === UserRole.WorkshopOwner}>
          <Stack.Screen name="workshop" />
        </Stack.Protected>
        <Stack.Protected guard={signedIn && role === UserRole.Admin}>
          <Stack.Screen name="admin" />
        </Stack.Protected>

        {/* Shared by every role. */}
        <Stack.Protected guard={signedIn}>
          <Stack.Screen name="support" />
          <Stack.Screen name="account" />
          <Stack.Screen name="subscription" />
        </Stack.Protected>

        <Stack.Screen name="legal" />
      </Stack>
      <ToastHost />
      <ConfirmSheetHost />
    </>
  );
}
