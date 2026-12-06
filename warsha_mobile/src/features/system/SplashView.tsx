/**
 * Brand splash: the logo at the native launch screen's size and position
 * (220pt wide, centred), so the hand-off is seamless; the tagline
 * sits under it without moving it, and the version at the bottom. Static:
 * motion in this identity only answers a touch. Shown for at least one
 * second after the native splash hides, as in the Flutter app.
 */
import { View } from 'react-native';
import Constants from 'expo-constants';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { MARK_ASPECT, Text, WarshaMark } from '@/components/ui';
import { localizeDigits } from '@/lib/locale';
import { useTheme } from '@/theme/ThemeProvider';

/** Matches expo-splash-screen's imageWidth in app.json. */
const MARK_WIDTH = 220;
const MARK_HEIGHT = MARK_WIDTH * MARK_ASPECT;

export function SplashView() {
  const { colors } = useTheme();
  const { t } = useTranslation();
  const insets = useSafeAreaInsets();
  const version = Constants.expoConfig?.version;

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <View className="flex-1 items-center justify-center">
        <WarshaMark size={MARK_WIDTH} />
        <View style={{ position: 'absolute', top: '50%', left: 24, right: 24, marginTop: MARK_HEIGHT / 2 + 24 }}>
          <Text variant="body" weight={500} style={{ color: colors.textSecondary, textAlign: 'center', fontSize: 18 }}>
            {t('splashTagline')}
          </Text>
        </View>
      </View>
      {version ? (
        <Text variant="caption" style={{ position: 'absolute', left: 0, right: 0, bottom: insets.bottom + 24, color: colors.textTertiary, textAlign: 'center', fontSize: 13 }}>
          {/* LTR isolate keeps "1.0.0" in order inside Arabic text. */}
          {t('versionLabel', { version: `\u2066${localizeDigits(version)}\u2069` })}
        </Text>
      ) : null}
    </View>
  );
}
