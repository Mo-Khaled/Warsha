/**
 * Entry route: shows the brand splash for a moment, then sends the user where
 * the Flutter splash did (SplashScreen._navigateWhenReady).
 */
import { useEffect, useState } from 'react';
import { Redirect } from 'expo-router';
import { SplashView } from '@/features/system/SplashView';
import { hasSelectedLanguage } from '@/lib/language';
import { prefs, PrefKey } from '@/lib/storage';
import { homeForRole } from '@/lib/routes';
import { useAuthStore } from '@/stores/auth';

const MIN_SPLASH_MS = 1000;
let splashShown = false;

export default function Index() {
  const status = useAuthStore((s) => s.status);
  const role = useAuthStore((s) => s.user?.role);
  const [waited, setWaited] = useState(splashShown);

  useEffect(() => {
    if (waited) return;
    const timer = setTimeout(() => {
      splashShown = true;
      setWaited(true);
    }, MIN_SPLASH_MS);
    return () => clearTimeout(timer);
  }, [waited]);

  if (!waited) return <SplashView />;

  if (status === 'authenticated' && role) return <Redirect href={homeForRole(role)} />;
  if (status === 'otpRequired') return <Redirect href="/verify-otp" />;
  if (!hasSelectedLanguage()) return <Redirect href="/language-select" />;
  if (!prefs.getBool(PrefKey.onboardingCompleted)) return <Redirect href="/onboarding" />;
  return <Redirect href="/login" />;
}
