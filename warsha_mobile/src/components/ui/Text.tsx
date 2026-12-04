import { Text as RNText, type TextProps as RNTextProps } from 'react-native';
import { useTranslation } from 'react-i18next';
import { fontFamily, typeScale, type FontWeight, type TextVariant } from '@/theme/fonts';

/** Flutter caps text scaling at 1.3 (MediaQuery textScaler clamp). */
export const MAX_FONT_SCALE = 1.3;

export interface TextProps extends RNTextProps {
  variant?: TextVariant;
  /** Override the variant's weight (the Arabic bump is not applied to overrides). */
  weight?: FontWeight;
  className?: string;
}

/**
 * Themed text: picks Cairo or Inter by language and the weight from the type
 * scale. Colour defaults to text-primary; override with className.
 */
export function Text({ variant = 'bodyMedium', weight, className, style, ...rest }: TextProps) {
  const { i18n } = useTranslation();
  const lang = i18n.language;
  const spec = typeScale[variant];
  const w = weight ?? (lang === 'ar' ? spec.ar : spec.en);
  return (
    <RNText
      maxFontSizeMultiplier={MAX_FONT_SCALE}
      className={`text-text-primary ${className ?? ''}`}
      style={[
        {
          fontFamily: fontFamily(lang, w),
          fontSize: spec.size,
          letterSpacing: variant === 'labelSmall' ? 0.2 : undefined,
          textAlign: 'auto',
        },
        style,
      ]}
      {...rest}
    />
  );
}
