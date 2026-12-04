/**
 * Glass surface for the floating layer (tab bar, round top-bar buttons,
 * sheets, toasts, bottom action bar), the way iOS 26 does it: real Liquid
 * Glass where the OS has it, a system material blur on older iOS, and a
 * translucent solid on Android (its blur is experimental and costly).
 * Content cards are not glass; they use `raised()` from theme/elevation.
 */
import type { ReactNode } from 'react';
import { Platform, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { BlurView } from 'expo-blur';
import { GlassView, isGlassEffectAPIAvailable, isLiquidGlassAvailable } from 'expo-glass-effect';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';

export const hasLiquidGlass = Platform.OS === 'ios' && isLiquidGlassAvailable() && isGlassEffectAPIAvailable();

export interface GlassProps {
  children?: ReactNode;
  /** Corner radius; glass needs it on the glass view itself, not a wrapper. */
  radius: number;
  /** Reacts to touch (Liquid Glass shimmer) – for buttons. */
  interactive?: boolean;
  /** Fallback blur weight: "chrome" for bars, "thin" for small buttons. */
  material?: 'chrome' | 'thin';
  style?: StyleProp<ViewStyle>;
}

export function Glass({ children, radius, interactive, material = 'chrome', style }: GlassProps) {
  const { scheme, colors } = useTheme();
  const edge = scheme === 'dark' ? 'rgba(255,255,255,0.12)' : 'rgba(255,255,255,0.7)';

  if (hasLiquidGlass) {
    return (
      <GlassView glassEffectStyle="regular" isInteractive={interactive} colorScheme={scheme} style={[{ borderRadius: radius }, style]}>
        {children}
      </GlassView>
    );
  }

  if (Platform.OS === 'ios') {
    const tint = material === 'chrome' ? (scheme === 'dark' ? 'systemChromeMaterialDark' : 'systemChromeMaterialLight') : scheme === 'dark' ? 'systemThinMaterialDark' : 'systemThinMaterialLight';
    return (
      <View style={[{ borderRadius: radius, overflow: 'hidden', borderWidth: StyleSheet.hairlineWidth, borderColor: edge }, style]}>
        <BlurView tint={tint} intensity={80} style={StyleSheet.absoluteFill} />
        {children}
      </View>
    );
  }

  return (
    <View style={[{ borderRadius: radius, overflow: 'hidden', backgroundColor: withAlpha(colors.surface, 0.94), borderWidth: StyleSheet.hairlineWidth, borderColor: colors.divider }, style]}>
      {children}
    </View>
  );
}

/** Soft floating shadow under glass chrome. Put it on a wrapper, not on the glass view. */
export function floatShadow(scheme: 'light' | 'dark'): ViewStyle {
  return {
    shadowColor: '#000',
    shadowOpacity: scheme === 'dark' ? 0.45 : 0.14,
    shadowRadius: 20,
    shadowOffset: { width: 0, height: 8 },
    elevation: 12,
  };
}
