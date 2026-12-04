/**
 * Password rules as a checklist card, shown while the password
 * field is focused. Met rules get a filled check and bold text; the thin bar
 * on top shows overall strength in the status colours.
 */
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { Icon, Text } from '@/components/ui';
import { CheckCircle, Circle } from '@/components/ui/icons';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';
import { passwordRules, passwordScore } from '../password';

export function PasswordStrength({ password, visible }: { password: string; visible: boolean }) {
  const { t } = useTranslation();
  const { colors, scheme } = useTheme();
  if (!visible) return null;

  const score = passwordScore(password);
  const tone = score <= 1 ? colors.error : score <= 3 ? colors.warning : colors.success;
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
    <View style={[{ marginTop: 10, padding: 16, borderRadius: 22, backgroundColor: colors.card }, raised(scheme)]}>
      <View className="flex-row items-center" style={{ gap: 10 }}>
        <View className="flex-row" style={{ flex: 1, gap: 4 }}>
          {[0, 1, 2, 3, 4].map((i) => (
            <View key={i} style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: i < score ? tone : colors.cardHighlightStrong }} />
          ))}
        </View>
        <Text variant="caption" weight={600} style={{ color: tone }}>
          {label}
        </Text>
      </View>
      <View style={{ marginTop: 12, gap: 8 }}>
        {rows.map(([met, text]) => (
          <View
            key={text}
            accessible
            accessibilityLabel={text}
            accessibilityState={{ checked: met }}
            className="flex-row items-center"
            style={{ gap: 8 }}
          >
            <Icon icon={met ? CheckCircle : Circle} size={18} color={met ? colors.textPrimary : colors.textTertiary} weight={met ? 'fill' : 'regular'} />
            <Text weight={met ? 600 : 400} style={{ flex: 1, fontSize: 15, color: met ? colors.textPrimary : colors.textTertiary }}>
              {text}
            </Text>
          </View>
        ))}
      </View>
    </View>
  );
}
