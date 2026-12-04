/** Port of warsha_app/lib/core/widgets/maintenance_screen.dart. */
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import { AppButton, Screen, Text } from '@/components/ui';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';

export function MaintenanceScreen({ message, onRetry }: { message?: string | null; onRetry: () => void }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Screen showBack={false} padding={32}>
      <View className="flex-1 items-center justify-center">
        <View
          style={{ width: 72, height: 72, borderRadius: 36, backgroundColor: withAlpha(colors.glowBlue, 0.13) }}
          className="items-center justify-center"
        >
          <MaterialIcons name="build-circle" size={36} color={colors.glowBlue} />
        </View>
        <Text variant="headlineSmall" weight={800} style={{ fontSize: 20, marginTop: 24, textAlign: 'center' }}>
          {t('maintenanceTitle')}
        </Text>
        <Text style={{ color: colors.textMuted, marginTop: 12, textAlign: 'center', lineHeight: 21 }}>
          {message || t('maintenanceDefault')}
        </Text>
        <View style={{ marginTop: 28, alignSelf: 'stretch' }}>
          <AppButton outlined icon="refresh" text={t('tryAgain')} onPress={onRetry} />
        </View>
      </View>
    </Screen>
  );
}
