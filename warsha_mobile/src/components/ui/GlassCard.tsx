/**
 * Frosted card. Port of warsha_app/lib/core/widgets/glass_card.dart.
 * Turn `blur` off for cards in long scrolling lists (real-time blur is costly).
 */
import type { ReactNode } from 'react';
import { View, type StyleProp, type ViewStyle } from 'react-native';
import { BlurView } from 'expo-blur';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { PressScale } from './PressScale';

export interface GlassCardProps {
  children: ReactNode;
  padding?: number;
  radius?: number;
  borderColor?: string;
  opacity?: number;
  blur?: boolean;
  onPress?: () => void;
  accessibilityLabel?: string;
  style?: StyleProp<ViewStyle>;
}

export function GlassCard({
  children,
  padding = 16,
  radius = 20,
  borderColor,
  opacity = 0.72,
  blur = true,
  onPress,
  accessibilityLabel,
  style,
}: GlassCardProps) {
  const { colors, scheme } = useTheme();

  const card = (
    <View
      style={[
        {
          borderRadius: radius,
          borderWidth: 1,
          borderColor: withAlpha(borderColor ?? colors.border, 0.72),
          shadowColor: '#000',
          shadowOpacity: scheme === 'dark' ? 0.4 : 0.1,
          shadowRadius: 24,
          shadowOffset: { width: 0, height: 16 },
          elevation: 4,
        },
        style,
      ]}
    >
      <View style={{ borderRadius: radius, overflow: 'hidden' }}>
        {blur ? <BlurView intensity={30} tint={scheme} style={{ position: 'absolute', inset: 0 }} /> : null}
        <View style={{ padding, backgroundColor: withAlpha(colors.card, opacity) }}>{children}</View>
      </View>
    </View>
  );

  if (!onPress) return card;
  return (
    <PressScale profile="card" onPress={onPress} accessibilityLabel={accessibilityLabel}>
      {card}
    </PressScale>
  );
}
