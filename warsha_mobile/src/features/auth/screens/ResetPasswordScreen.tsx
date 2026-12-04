/** Port of reset_password_screen.dart. */
import { useState } from 'react';
import { View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { AppButton, AppTextField, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { PasswordField } from '../components/PasswordField';
import { PasswordStrength } from '../components/PasswordStrength';
import { validatePassword } from '../password';
import { normalizeOtp } from '../otp';

type Field = 'email' | 'code' | 'password' | 'confirm';

export function ResetPasswordScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const params = useLocalSearchParams<{ email?: string }>();
  const resetPassword = useAuthStore((s) => s.resetPassword);
  const [form, setForm] = useState({ email: params.email ?? '', code: '', password: '', confirm: '' });
  const [errors, setErrors] = useState<Partial<Record<Field, string>>>({});
  const [pwFocused, setPwFocused] = useState(false);

  const set = (k: Field) => (v: string) => {
    setForm((f) => ({ ...f, [k]: k === 'code' ? normalizeOtp(v) : v }));
    setErrors((e) => ({ ...e, [k]: undefined }));
  };

  const mutation = useMutation({
    mutationFn: () => resetPassword(form.email.trim(), form.code, form.password.trim()),
    onSuccess: () => {
      toast.success(t('passwordResetSuccess'));
      router.dismissTo('/login');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const submit = () => {
    const e: Partial<Record<Field, string>> = {};
    if (!form.email.trim()) e.email = t('required');
    if (form.code.length !== 6) e.code = t('otpMustBeSixDigits');
    const pw = validatePassword(form.password, t);
    if (pw) e.password = pw;
    if (!form.confirm) e.confirm = t('required');
    else if (form.confirm.trim() !== form.password.trim()) e.confirm = t('passwordsDoNotMatch');
    setErrors(e);
    if (Object.values(e).some(Boolean)) return;
    mutation.mutate();
  };

  return (
    <Screen title={t('resetPassword')} scroll padding={24}>
      <View style={{ gap: 16 }}>
        <AppTextField
          label={t('email')}
          value={form.email}
          onChangeText={set('email')}
          error={errors.email}
          keyboardType="email-address"
          autoCapitalize="none"
          autoCorrect={false}
          prefix={<MaterialIcons name="mail-outline" size={22} color={colors.textSecondary} />}
        />
        <AppTextField
          label={t('verificationCode')}
          value={form.code}
          onChangeText={set('code')}
          error={errors.code}
          keyboardType="number-pad"
          textContentType="oneTimeCode"
          autoComplete="one-time-code"
          prefix={<MaterialIcons name="pin" size={22} color={colors.textSecondary} />}
        />
        <Text weight={700} style={{ fontSize: 15, marginTop: 4 }}>
          {t('newPasswordSection')}
        </Text>
        <View>
          <PasswordField
            label={t('newPassword')}
            value={form.password}
            onChangeText={set('password')}
            error={errors.password}
            autoComplete="new-password"
            textContentType="newPassword"
            onFocus={() => setPwFocused(true)}
            onBlur={() => setPwFocused(false)}
          />
          <PasswordStrength password={form.password} visible={pwFocused} />
        </View>
        <PasswordField
          label={t('confirmPassword')}
          value={form.confirm}
          onChangeText={set('confirm')}
          error={errors.confirm}
          autoComplete="new-password"
          textContentType="newPassword"
          returnKeyType="done"
          onSubmitEditing={submit}
        />
        <View style={{ marginTop: 8 }}>
          <AppButton text={t('resetPassword')} loading={mutation.isPending} onPress={submit} />
        </View>
      </View>
    </Screen>
  );
}
