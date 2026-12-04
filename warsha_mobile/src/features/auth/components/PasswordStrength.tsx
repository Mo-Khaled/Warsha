/** Strength bar + checklist shown while the password field is focused. */
import { View } from 'react-native';
import Animated, { FadeIn, FadeOut, LinearTransition } from 'react-native-reanimated';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import { Text } from '@/components/ui';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { passwordRules, passwordScore } from '../password';

const ORANGE = '#FF9800';

export function PasswordStrength({ password, visible }: { password: string; visible: boolean }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  if (!visible) return null;

  const score = passwordScore(password);
  const tone =
    score <= 1 ? colors.error : score === 2 ? ORANGE : score === 3 ? colors.warning : score === 4 ? colors.primaryLight : colors.success;
  const label =
    score <= 1
      ? t('passwordStrengthVeryWeak')
      : score === 2
        ? t('passwordStrengthWeak')
        : score === 3
          ? t('passwordStrengthFair')
          : score === 4
            ? t('passwordStrengthGood')
            : t('passwordStrengthStrong');

  const rows: [boolean, string][] = [
    [passwordRules.hasMinLength(password), t('passwordRequirementLength')],
    [passwordRules.hasUppercase(password), t('passwordRequirementUppercase')],
    [passwordRules.hasLowercase(password), t('passwordRequirementLowercase')],
    [passwordRules.hasDigit(password), t('passwordRequirementNumber')],
    [passwordRules.hasSpecial(password), t('passwordRequirementSpecial')],
  ];

  return (
    <Animated.View
      entering={FadeIn.duration(220)}
      exiting={FadeOut.duration(150)}
      layout={LinearTransition}
      style={{
        marginTop: 8,
        padding: 16,
        borderRadius: 12,
        backgroundColor: colors.card,
        shadowColor: '#000',
        shadowOpacity: 0.25,
        shadowRadius: 16,
        shadowOffset: { width: 0, height: 4 },
        elevation: 4,
      }}
    >
      <View className="flex-row" style={{ gap: 4 }}>
        {[0, 1, 2, 3, 4].map((i) => (
          <View key={i} style={{ flex: 1, height: 5, borderRadius: 3, backgroundColor: i < score ? tone : colors.border }} />
        ))}
      </View>
      <Text weight={600} style={{ fontSize: 12, color: tone, marginTop: 6 }}>
        {label}
      </Text>
      <Text weight={500} style={{ fontSize: 12, color: withAlpha(colors.textPrimary, 0.6), marginTop: 12, marginBottom: 8 }}>
        {t('passwordMustContain')}
      </Text>
      {rows.map(([met, text]) => (
        <View key={text} className="flex-row items-center" style={{ paddingVertical: 3, gap: 8 }}>
          <MaterialIcons name={met ? 'check' : 'close'} size={16} color={met ? colors.success : colors.textSecondary} />
          <Text style={{ fontSize: 13, color: withAlpha(colors.textPrimary, met ? 0.9 : 0.4) }}>{text}</Text>
        </View>
      ))}
    </Animated.View>
  );
}
