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
import { syncLayoutDirection } from '@/lib/language';
import { useAuthStore, UserRole } from '@/stores/auth';
import { ThemeProvider, useTheme } from '@/theme/ThemeProvider';
import { fontAssets } from '@/theme/fonts';
import { MaintenanceScreen } from '@/features/system/MaintenanceScreen';
import { ConfirmSheetHost, ToastHost } from '@/components/ui';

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

  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <QueryClientProvider client={queryClient}>
        <LocaleProvider direction={i18n.language === 'ar' ? 'rtl' : 'ltr'}>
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
