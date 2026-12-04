/** Port of login_screen.dart. */
import { useRef, useState } from 'react';
import { Pressable, View, type TextInputInstance } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { isApiError } from '@warsha/api';
import { AppButton, AppTextField, EntranceFadeSlide, PressScale, Screen, Text, toast, WarshaLogo } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { prefs, PrefKey } from '@/lib/storage';
import { isAccountDisabled, useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { authErrorTarget } from '../password';
import { PasswordField } from '../components/PasswordField';

export function LoginScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const login = useAuthStore((s) => s.login);
  const passwordRef = useRef<TextInputInstance>(null);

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
    <Screen showBack={false} scroll padding={24}>
      <View style={{ height: 40 }} />
      <EntranceFadeSlide>
        <View className="items-center">
          <View
            style={{
              padding: 6,
              borderRadius: 999,
              shadowColor: colors.glowBlue,
              shadowOpacity: 0.45,
              shadowRadius: 36,
              shadowOffset: { width: 0, height: 0 },
            }}
          >
            <WarshaLogo size={96} />
          </View>
        </View>
      </EntranceFadeSlide>
      <EntranceFadeSlide delay={90}>
        <Text weight={800} style={{ fontSize: 28, textAlign: 'center', marginTop: 24 }}>
          {t('welcome')}
        </Text>
        <Text style={{ color: colors.textTertiary, textAlign: 'center', marginTop: 6 }}>{t('signInToContinue')}</Text>
      </EntranceFadeSlide>

      <EntranceFadeSlide delay={170}>
        <View style={{ marginTop: 40, gap: 16 }}>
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
            prefix={<MaterialIcons name="mail-outline" size={22} color={colors.textSecondary} />}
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
        <View className="flex-row items-center" style={{ marginTop: 4 }}>
          <Pressable
            onPress={() => setRememberMe((v) => !v)}
            accessibilityRole="checkbox"
            accessibilityState={{ checked: rememberMe }}
            className="flex-row items-center"
            style={{ gap: 8, paddingVertical: 12 }}
          >
            <MaterialIcons
              name={rememberMe ? 'check-box' : 'check-box-outline-blank'}
              size={24}
              color={rememberMe ? colors.glowBlue : colors.textMuted}
            />
            <Text style={{ fontSize: 13, color: colors.textMuted }}>{t('rememberMe')}</Text>
          </Pressable>
          <View className="flex-1" />
          <PressScale haptic={false} onPress={() => router.push('/forgot-password')} style={{ padding: 8 }}>
            <Text style={{ color: colors.glowBlue }}>{t('forgotPassword')}</Text>
          </PressScale>
        </View>
      </EntranceFadeSlide>

      <EntranceFadeSlide delay={250}>
        <View style={{ marginTop: 8 }}>
          <AppButton text={t('login')} loading={mutation.isPending} onPress={submit} testID="login-submit" />
        </View>
      </EntranceFadeSlide>

      <EntranceFadeSlide delay={320}>
        <View className="flex-row items-center justify-center" style={{ marginTop: 20 }}>
          <Text style={{ color: colors.textMuted }}>{t('dontHaveAccount')}</Text>
          <PressScale haptic={false} onPress={() => router.push('/register')} style={{ padding: 8 }}>
            <Text weight={700} style={{ color: colors.glowBlue }}>
              {t('register')}
            </Text>
          </PressScale>
        </View>
      </EntranceFadeSlide>
    </Screen>
  );
}
