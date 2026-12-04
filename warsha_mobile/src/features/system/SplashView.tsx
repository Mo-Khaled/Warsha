/**
 * Brand splash: the plate mark, one tagline line and the version. Static:
 * motion in this identity only answers a touch. Shown for at least one
 * second after the native splash hides, as in the Flutter app.
 */
import { View } from 'react-native';
import Constants from 'expo-constants';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Text, WarshaLogo } from '@/components/ui';
import { localizeDigits } from '@/lib/locale';
import { useTheme } from '@/theme/ThemeProvider';

export function SplashView() {
  const { colors } = useTheme();
  const { t } = useTranslation();
  const insets = useSafeAreaInsets();
  const version = Constants.expoConfig?.version;

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <View className="flex-1 items-center justify-center px-6">
        <WarshaLogo size={136} />
        <Text variant="body" weight={500} style={{ color: colors.textSecondary, marginTop: 22, textAlign: 'center', fontSize: 18 }}>
          {t('splashTagline')}
        </Text>
      </View>
      {version ? (
        <Text variant="caption" style={{ color: colors.textTertiary, textAlign: 'center', marginBottom: insets.bottom + 24, fontSize: 13 }}>
          {/* LTR isolate keeps "1.0.0" in order inside Arabic text. */}
          {t('versionLabel', { version: `\u2066${localizeDigits(version)}\u2069` })}
        </Text>
      ) : null}
    </View>
  );
}
