/**
 * The brand mark: "ورشة" on a licence-plate shape, black and white. The band
 * and border use the primary ink, so the mark inverts in dark mode.
 * `size` is the mark's width; the wordmark is fixed (not translated).
 */
import { View } from 'react-native';
import { useTheme } from '@/theme/ThemeProvider';
import { Text } from './Text';

export function WarshaLogo({ size = 136 }: { size?: number }) {
  const { colors } = useTheme();
  const u = size / 136;
  return (
    <View
      accessible
      accessibilityRole="image"
      accessibilityLabel="Warsha ورشة"
      style={{ width: size, borderRadius: 16 * u, borderWidth: 4 * u, borderColor: colors.primary, backgroundColor: colors.card, overflow: 'hidden', direction: 'ltr' }}
    >
      <View style={{ height: 26 * u, backgroundColor: colors.primary, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 5 * u }}>
        {[0, 1, 2].map((i) => (
          <View key={i} style={{ width: 6 * u, height: 6 * u, borderRadius: 3 * u, backgroundColor: colors.onPrimary }} />
        ))}
      </View>
      <View style={{ alignItems: 'center', justifyContent: 'center', paddingTop: 2 * u, paddingBottom: 8 * u }}>
        <Text weight={700} allowFontScaling={false} style={{ fontSize: 38 * u, lineHeight: 52 * u, color: colors.textPrimary }}>
          ورشة
        </Text>
      </View>
    </View>
  );
}
