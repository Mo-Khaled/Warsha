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
  /**
   * "clear" lets more of the content behind show through (the tab bar): clear
   * Liquid Glass with a light tint, an ultra-thin blur on older iOS and a more
   * see-through fill on Android, plus a brighter rim.
   */
  variant?: 'regular' | 'clear';
  /** Clear glass only: how much of the background colour is laid over it (0–1). Raise it where text sits on the glass. */
  tint?: number;
  style?: StyleProp<ViewStyle>;
}

export function Glass({ children, radius, interactive, material = 'chrome', variant = 'regular', tint, style }: GlassProps) {
  const { scheme, colors } = useTheme();
  const clear = variant === 'clear';
  const dark = scheme === 'dark';
  const edge = clear ? (dark ? 'rgba(255,255,255,0.22)' : 'rgba(255,255,255,0.9)') : dark ? 'rgba(255,255,255,0.12)' : 'rgba(255,255,255,0.7)';

  // Clear glass gets a translucent layer of the background colour: Liquid
  // Glass's own tint barely hides what is behind, so this sets the frosting.
  const veil = clear ? (
    <View pointerEvents="none" style={[StyleSheet.absoluteFill, { borderRadius: radius, backgroundColor: withAlpha(colors.background, tint ?? (dark ? 0.6 : 0.55)) }]} />
  ) : null;

  if (hasLiquidGlass) {
    return (
      <GlassView
        glassEffectStyle={clear ? 'clear' : 'regular'}
        isInteractive={interactive}
        colorScheme={scheme}
        style={[{ borderRadius: radius }, style]}
      >
        {veil}
        {children}
      </GlassView>
    );
  }

  if (Platform.OS === 'ios') {
    const blurTint = clear
      ? dark
        ? 'systemThinMaterialDark'
        : 'systemThinMaterialLight'
      : material === 'chrome'
        ? dark
          ? 'systemChromeMaterialDark'
          : 'systemChromeMaterialLight'
        : dark
          ? 'systemThinMaterialDark'
          : 'systemThinMaterialLight';
    return (
      <View style={[{ borderRadius: radius, overflow: 'hidden', borderWidth: clear ? 1 : StyleSheet.hairlineWidth, borderColor: edge }, style]}>
        <BlurView tint={blurTint} intensity={clear ? 60 : 80} style={StyleSheet.absoluteFill} />
        {veil}
        {children}
      </View>
    );
  }

  return (
    <View
      style={[
        { borderRadius: radius, overflow: 'hidden', backgroundColor: withAlpha(colors.surface, clear ? 0.9 : 0.94), borderWidth: StyleSheet.hairlineWidth, borderColor: colors.divider },
        style,
      ]}
    >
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
