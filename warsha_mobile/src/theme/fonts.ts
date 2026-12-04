/**
 * Rubik for Arabic and Latin (design/reference/00-identity.png).
 * React Native picks the weight by font file, and Android ignores fontWeight
 * on custom fonts, so each weight is loaded as its own family and selected by
 * name through fontFamily().
 */
import { Rubik_400Regular, Rubik_500Medium, Rubik_600SemiBold, Rubik_700Bold } from '@expo-google-fonts/rubik';

export const fontAssets = { Rubik_400Regular, Rubik_500Medium, Rubik_600SemiBold, Rubik_700Bold };

export type FontWeight = 400 | 500 | 600 | 700;

const FAMILY: Record<FontWeight, keyof typeof fontAssets> = {
  400: 'Rubik_400Regular',
  500: 'Rubik_500Medium',
  600: 'Rubik_600SemiBold',
  700: 'Rubik_700Bold',
};

export const fontFamily = (weight: FontWeight): string => FAMILY[weight];

type Style = { size: number; lineHeight: number; weight: FontWeight };

/** The identity's type scale. Section labels are sentence case, never uppercase. */
const scale = {
  largeTitle: { size: 34, lineHeight: 44, weight: 700 },
  title: { size: 28, lineHeight: 36, weight: 700 },
  title2: { size: 22, lineHeight: 30, weight: 700 },
  headline: { size: 17, lineHeight: 24, weight: 600 },
  body: { size: 16, lineHeight: 25, weight: 400 },
  subhead: { size: 14, lineHeight: 20, weight: 500 },
  caption: { size: 12, lineHeight: 16, weight: 500 },
  /** Big values; the unit next to it is body size, weight 500, text-secondary. */
  number: { size: 36, lineHeight: 42, weight: 700 },
} as const satisfies Record<string, Style>;

/**
 * Pre-redesign variant names, mapped onto the new scale so unrestyled screens
 * keep rendering. Delete each one once no screen uses it.
 */
const legacy = {
  displaySmall: scale.title,
  headlineSmall: scale.title2,
  titleLarge: scale.headline,
  titleMedium: scale.headline,
  bodyLarge: scale.body,
  bodyMedium: { size: 14, lineHeight: 20, weight: 400 },
  labelLarge: scale.subhead,
  labelSmall: scale.caption,
} as const satisfies Record<string, Style>;

export const typeScale = { ...scale, ...legacy };

export type TextVariant = keyof typeof typeScale;
