/**
 * Sign in. Start-aligned plate mark and large title, email and password,
 * remember-me and forgot-password on one row, black primary button. The
 * bottom row switches language and says when data is shared.
 */
import { useRef, useState } from 'react';
import { Pressable, View, type TextInputInstance } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { isApiError } from '@warsha/api';
import { AppButton, AppTextField, Icon, PressScale, Screen, Text, toast, WarshaMark } from '@/components/ui';
import { Check, Envelope, ShieldCheck, Translate } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { setLanguage } from '@/lib/language';
import { prefs, PrefKey } from '@/lib/storage';
import { isAccountDisabled, useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';
import { authErrorTarget } from '../password';
import { GoogleButton, useGoogleLogin } from '../components/GoogleButton';
import { PasswordField } from '../components/PasswordField';

export function LoginScreen() {
  const { t, i18n } = useTranslation();
  const { colors, scheme } = useTheme();
  const otherLang = i18n.language === 'ar' ? 'en' : 'ar';
  const login = useAuthStore((s) => s.login);
  const passwordRef = useRef<TextInputInstance>(null);

  const google = useGoogleLogin();
  const remembered = prefs.get(PrefKey.rememberedEmail);
  const [email, setEmail] = useState(remembered ?? '');
  const [password, setPassword] = useState('');
  const [rememberMe, setRememberMe] = useState(remembered != null);
  const [emailError, setEmailError] = useState<string>();
  const [passwordError, setPasswordError] = useState<string>();

  const mutation = useMutation({
    mutationFn: () => login(email.trim(), password),
    onSuccess: () => {
      // Runs for both a full sign-in and an OTP hand-off, as in Flutter
      // (which persisted it only on Authenticated; the email is the same).
      if (rememberMe) prefs.set(PrefKey.rememberedEmail, email.trim());
      else prefs.remove(PrefKey.rememberedEmail);
    },
    onError: (e) => {
      if (isAccountDisabled(e)) {
        router.push('/account-disabled');
        return;
      }
      const message = errorMessage(e, t);
      const target = isApiError(e) && e.kind !== 'network' ? authErrorTarget(message) : 'generic';
      if (target === 'email') setEmailError(message);
      else if (target === 'password') setPasswordError(message);
      else toast.error(message);
    },
  });

  const submit = () => {
    setEmailError(undefined);
    setPasswordError(undefined);
    const eErr = email.trim() ? undefined : t('email');
    const pErr = password ? undefined : t('password');
    if (eErr || pErr) {
      setEmailError(eErr);
      setPasswordError(pErr);
      return;
    }
    mutation.mutate();
  };

  return (
    <Screen showBack={false} scroll padding={20}>
      <View style={{ alignItems: 'flex-start', marginTop: 36 }}>
        <WarshaMark size={160} />
      </View>
      <Text accessibilityRole="header" variant="title" style={{ fontSize: 32, lineHeight: 42, marginTop: 28 }}>
        {t('welcome')}
      </Text>
      <Text variant="body" style={{ color: colors.textSecondary, marginTop: 4 }}>
        {t('signInToContinue')}
      </Text>

      <View style={{ marginTop: 32, gap: 16 }}>
        <AppTextField
          label={t('email')}
          value={email}
          onChangeText={(v) => {
            setEmail(v);
            if (emailError) setEmailError(undefined);
          }}
          keyboardType="email-address"
          autoCapitalize="none"
          autoCorrect={false}
          autoComplete="email"
          textContentType="username"
          returnKeyType="next"
          onSubmitEditing={() => passwordRef.current?.focus()}
          error={emailError}
          icon={Envelope}
          testID="login-email"
        />
        <PasswordField
          ref={passwordRef}
          label={t('password')}
          value={password}
          onChangeText={(v) => {
            setPassword(v);
            if (passwordError) setPasswordError(undefined);
          }}
          autoComplete="current-password"
          textContentType="password"
          returnKeyType="done"
          onSubmitEditing={submit}
          error={passwordError}
          testID="login-password"
        />
      </View>

      <View className="flex-row items-center" style={{ marginTop: 6, marginBottom: 14 }}>
        <Pressable
          onPress={() => setRememberMe((v) => !v)}
          accessibilityRole="checkbox"
          accessibilityState={{ checked: rememberMe }}
          className="flex-row items-center"
          style={{ gap: 10, paddingVertical: 12 }}
        >
          <View
            style={{
              width: 22,
              height: 22,
              borderRadius: 7,
              alignItems: 'center',
              justifyContent: 'center',
              backgroundColor: rememberMe ? colors.primary : 'transparent',
              borderWidth: rememberMe ? 0 : 1.5,
              borderColor: colors.textTertiary,
            }}
          >
            {rememberMe ? <Icon icon={Check} size={14} color={colors.onPrimary} weight="bold" /> : null}
          </View>
          <Text style={{ fontSize: 15, color: colors.textSecondary }}>{t('rememberMe')}</Text>
        </Pressable>
        <View className="flex-1" />
        <PressScale haptic={false} accessibilityRole="link" onPress={() => router.push('/forgot-password')} style={{ paddingVertical: 12 }}>
          <Text weight={600} style={{ fontSize: 15 }}>
            {t('forgotPassword')}
          </Text>
        </PressScale>
      </View>

      <AppButton text={t('login')} loading={mutation.isPending} disabled={google.isPending} onPress={submit} testID="login-submit" />
      <View style={{ marginTop: 16 }}>
        <GoogleButton onPress={() => google.mutate()} loading={google.isPending} disabled={mutation.isPending} />
      </View>

      <View className="flex-row items-center justify-center" style={{ marginTop: 18, gap: 6 }}>
        <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('dontHaveAccount')}</Text>
        <PressScale haptic={false} accessibilityRole="link" onPress={() => router.push('/register')} style={{ paddingVertical: 8 }}>
          <Text weight={700} style={{ fontSize: 15, textDecorationLine: 'underline' }}>
            {t('register')}
          </Text>
        </PressScale>
      </View>

      <View style={{ flex: 1, minHeight: 32 }} />
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <PressScale
          onPress={() => void setLanguage(otherLang)}
          accessibilityRole="button"
          accessibilityLabel={otherLang === 'ar' ? t('arabic') : t('english')}
          style={[
            { flexDirection: 'row', alignItems: 'center', gap: 8, height: 40, paddingHorizontal: 14, borderRadius: 20, backgroundColor: colors.card },
            raised(scheme, 'control'),
          ]}
        >
          <Icon icon={Translate} size={18} color={colors.accent} weight="bold" />
          <Text weight={600} style={{ fontSize: 15, writingDirection: otherLang === 'ar' ? 'rtl' : 'ltr' }}>
            {otherLang === 'ar' ? 'العربية' : 'English'}
          </Text>
        </PressScale>
        <View className="flex-row items-center" style={{ flex: 1, gap: 6 }}>
          <Icon icon={ShieldCheck} size={16} color={colors.success} weight="fill" />
          <Text style={{ flex: 1, fontSize: 13, lineHeight: 18, color: colors.textSecondary }}>{t('loginPrivacyNote')}</Text>
        </View>
      </View>
    </Screen>
  );
}
