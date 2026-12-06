/**
 * "Continue with Google": the neutral pill of AppButton with Google's
 * four-colour G (their branding asks for the official mark, unaltered), and an
 * "or" rule to set it apart from the email form. Renders nothing where Google
 * sign-in can't run (Expo Go, web, missing client IDs).
 */
import { ActivityIndicator, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { ApiErrorCode, isApiError } from '@warsha/api';
import { PressScale, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { googleSignInAvailable } from '@/lib/googleSignIn';
import { isAccountDisabled, useAuthStore, type UserRole } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';

/** Runs Google sign-in; errors become toasts (or the account-disabled screen). The root layout routes on success. */
export function useGoogleLogin(role?: UserRole) {
  const { t } = useTranslation();
  const loginWithGoogle = useAuthStore((s) => s.loginWithGoogle);
  return useMutation({
    mutationFn: () => loginWithGoogle(role),
    onError: (e) => {
      if (isAccountDisabled(e)) {
        router.push('/account-disabled');
        return;
      }
      if (isApiError(e) && e.is(ApiErrorCode.GoogleSignInNotForAdmins)) toast.error(t('googleNotForAdmins'));
      else if (isApiError(e) && e.is(ApiErrorCode.GoogleSignInUnavailable)) toast.error(t('googleSignInUnavailable'));
      else if (isApiError(e)) toast.error(e.is(ApiErrorCode.InvalidGoogleToken) ? t('googleSignInFailed') : errorMessage(e, t));
      // Errors from the Google SDK itself (no network, misconfiguration).
      else toast.error(t('googleSignInFailed'));
    },
  });
}

function GoogleG({ size = 20 }: { size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 48 48">
      <Path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z" />
      <Path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z" />
      <Path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z" />
      <Path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z" />
    </Svg>
  );
}

export function GoogleButton({ onPress, loading, disabled }: { onPress: () => void; loading?: boolean; disabled?: boolean }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  if (!googleSignInAvailable) return null;
  const label = t('continueWithGoogle');
  return (
    <View style={{ gap: 16 }}>
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <View style={{ flex: 1, height: 1, backgroundColor: colors.divider }} />
        <Text style={{ color: colors.textTertiary, fontSize: 14 }}>{t('orDivider')}</Text>
        <View style={{ flex: 1, height: 1, backgroundColor: colors.divider }} />
      </View>
      <PressScale
        onPress={onPress}
        disabled={disabled || loading}
        accessibilityRole="button"
        accessibilityLabel={label}
        accessibilityState={{ disabled: !!(disabled || loading), busy: !!loading }}
        style={{ minHeight: 50, borderRadius: 25, backgroundColor: colors.cardHighlight, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 20 }}
      >
        {loading ? (
          <ActivityIndicator color={colors.textPrimary} />
        ) : (
          <View className="flex-row items-center" style={{ gap: 10 }}>
            <GoogleG />
            <Text weight={600} style={{ fontSize: 17, color: colors.textPrimary }} numberOfLines={1}>
              {label}
            </Text>
          </View>
        )}
      </PressScale>
    </View>
  );
}
