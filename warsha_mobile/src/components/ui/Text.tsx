import { Text as RNText, StyleSheet, type TextProps as RNTextProps } from 'react-native';
import { fontFamily, typeScale, type FontWeight, type TextVariant } from '@/theme/fonts';

/** Text scaling cap from the identity (maxFontSizeMultiplier 1.3). */
export const MAX_FONT_SCALE = 1.3;

export interface TextProps extends RNTextProps {
  variant?: TextVariant;
  /**
   * Override the variant's weight. 800 is accepted from pre-redesign screens
   * and drawn as 700, Rubik's heaviest loaded weight.
   */
  weight?: FontWeight | 800;
  className?: string;
}

/**
 * Themed text in Rubik with the identity's size, line height and weight.
 * Colour defaults to text-primary; override with className or style.
 */
export function Text({ variant = 'bodyMedium', weight, className, style, ...rest }: TextProps) {
  const spec = typeScale[variant];
  const w: FontWeight = weight === 800 ? 700 : (weight ?? spec.weight);
  // A size override keeps the variant's line-height ratio instead of its fixed
  // line height, which would clip larger text.
  const flat = StyleSheet.flatten(style) ?? {};
  const size = flat.fontSize ?? spec.size;
  const lineHeight = flat.lineHeight ?? Math.round((size * spec.lineHeight) / spec.size);
  return (
    <RNText
      maxFontSizeMultiplier={MAX_FONT_SCALE}
      className={`text-text-primary ${className ?? ''}`}
      style={[{ fontFamily: fontFamily(w), fontSize: spec.size, textAlign: 'auto' }, style, { lineHeight }]}
      {...rest}
    />
  );
}
