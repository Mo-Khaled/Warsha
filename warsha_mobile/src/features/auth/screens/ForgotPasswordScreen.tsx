/** Port of forgot_password_screen.dart. */
import { useState } from 'react';
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { AppButton, AppTextField, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';

export function ForgotPasswordScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const forgotPassword = useAuthStore((s) => s.forgotPassword);
  const [email, setEmail] = useState('');
  const [error, setError] = useState<string>();

  const mutation = useMutation({
    mutationFn: () => forgotPassword(email.trim()),
    onSuccess: () => router.push({ pathname: '/reset-password', params: { email: email.trim() } }),
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const submit = () => {
    if (!email.trim()) {
      setError(t('required'));
      return;
    }
    mutation.mutate();
  };

  return (
    <Screen title={t('forgotPassword')} scroll padding={24}>
      <View className="items-center" style={{ marginTop: 16 }}>
        <View
          style={{ width: 64, height: 64, borderRadius: 32, backgroundColor: withAlpha(colors.glowBlue, 0.13) }}
          className="items-center justify-center"
        >
          <MaterialIcons name="lock-reset" size={28} color={colors.glowBlue} />
        </View>
      </View>
      <Text weight={800} style={{ fontSize: 22, textAlign: 'center', marginTop: 20 }}>
        {t('forgotPasswordTitle')}
      </Text>
      <Text style={{ color: colors.textMuted, textAlign: 'center', marginTop: 8 }}>{t('forgotPasswordDescription')}</Text>
      <View style={{ marginTop: 32, gap: 24 }}>
        <AppTextField
          label={t('email')}
          value={email}
          onChangeText={(v) => {
            setEmail(v);
            setError(undefined);
          }}
          error={error}
          keyboardType="email-address"
          autoCapitalize="none"
          autoCorrect={false}
          autoComplete="email"
          returnKeyType="send"
          onSubmitEditing={submit}
          prefix={<MaterialIcons name="mail-outline" size={22} color={colors.textSecondary} />}
        />
        <AppButton text={t('sendResetCode')} loading={mutation.isPending} onPress={submit} />
      </View>
    </Screen>
  );
}
