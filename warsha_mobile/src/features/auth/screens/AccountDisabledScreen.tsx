/** Port of support/presentation/screens/account_disabled_screen.dart. */
import { Linking, View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import { AppButton, Screen, Text } from '@/components/ui';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';

export const SUPPORT_EMAIL = 'support@warsha.app';

export function AccountDisabledScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();

  const emailSupport = () => {
    const subject = encodeURIComponent(t('accountDisabledMailSubject'));
    void Linking.openURL(`mailto:${SUPPORT_EMAIL}?subject=${subject}`).catch(() => undefined);
  };

  return (
    <Screen title={t('accountDisabledTitle')} padding={32}>
      <View className="flex-1 items-center justify-center">
        <View
          style={{ width: 80, height: 80, borderRadius: 40, backgroundColor: withAlpha(colors.error, 0.12) }}
          className="items-center justify-center"
        >
          <MaterialIcons name="block" size={40} color={colors.error} />
        </View>
        <Text weight={800} style={{ fontSize: 20, textAlign: 'center', marginTop: 24 }}>
          {t('accountDisabledHeading')}
        </Text>
        <Text style={{ color: colors.textMuted, textAlign: 'center', marginTop: 12, lineHeight: 21 }}>
          {t('accountDisabledBody')}
        </Text>
        <View style={{ alignSelf: 'stretch', marginTop: 32 }}>
          <AppButton icon="email" text={t('emailSupport')} onPress={emailSupport} />
        </View>
      </View>
    </Screen>
  );
}
