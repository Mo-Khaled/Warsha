/**
 * Cairo for Arabic, Inter for English, as in the Flutter theme (google_fonts).
 * React Native selects weight by font file, so each weight is its own family.
 */
import {
  Cairo_400Regular,
  Cairo_500Medium,
  Cairo_600SemiBold,
  Cairo_700Bold,
  Cairo_800ExtraBold,
} from '@expo-google-fonts/cairo';
import {
  Inter_400Regular,
  Inter_500Medium,
  Inter_600SemiBold,
  Inter_700Bold,
  Inter_800ExtraBold,
} from '@expo-google-fonts/inter';

export const fontAssets = {
  Cairo_400Regular,
  Cairo_500Medium,
  Cairo_600SemiBold,
  Cairo_700Bold,
  Cairo_800ExtraBold,
  Inter_400Regular,
  Inter_500Medium,
  Inter_600SemiBold,
  Inter_700Bold,
  Inter_800ExtraBold,
};

export type FontWeight = 400 | 500 | 600 | 700 | 800;

const WEIGHT_SUFFIX: Record<FontWeight, string> = {
  400: '400Regular',
  500: '500Medium',
  600: '600SemiBold',
  700: '700Bold',
  800: '800ExtraBold',
};

export function fontFamily(lang: string, weight: FontWeight): string {
  return `${lang === 'ar' ? 'Cairo' : 'Inter'}_${WEIGHT_SUFFIX[weight]}`;
}

/**
 * Type scale from AppTheme. Arabic gets each weight one step heavier: Cairo's
 * lighter weights have less stroke contrast than Inter's, so the same numeric
 * weight reads thinner in Arabic.
 */
export const typeScale = {
  displaySmall: { size: 28, en: 700, ar: 800 },
  headlineSmall: { size: 22, en: 700, ar: 800 },
  titleLarge: { size: 18, en: 600, ar: 700 },
  titleMedium: { size: 16, en: 600, ar: 700 },
  bodyLarge: { size: 15, en: 400, ar: 500 },
  bodyMedium: { size: 14, en: 400, ar: 500 },
  labelLarge: { size: 13, en: 600, ar: 700 },
  labelSmall: { size: 11, en: 500, ar: 600 },
} as const satisfies Record<string, { size: number; en: FontWeight; ar: FontWeight }>;

export type TextVariant = keyof typeof typeScale;
