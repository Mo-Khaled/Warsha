/**
 * Colour tokens for the monochrome identity (design/reference/00-identity.png).
 *
 * One action colour: black in light mode, white in dark mode. Red only for
 * errors and destructive actions. "A little colour" (user decision,
 * 2026-12-04): an accent, a success green and a warning amber for small
 * marks only (active tab, done steps, completed status, switches, stars,
 * icon tiles); buttons and text stay monochrome. The accent is the logo's
 * orange (2026-12-06), a shade darker in light mode so small text stays legible. The eight category colours
 * tint the Services tiles and service icons (`categoryColors`).
 *
 * This file is the single source: ThemeProvider turns every token into a CSS
 * variable (`--color-card-highlight: 236 236 233`) that tailwind.config.js reads
 * as `rgb(var(--color-…) / <alpha-value>)`, and `useTheme().colors` hands the
 * same hex values to icons, SVG and native props.
 */

const coreLight = {
  background: '#F3F3F1',
  surface: '#FFFFFF',
  card: '#FFFFFF',
  cardHighlight: '#ECECE9',
  cardHighlightStrong: '#D2D2CD',
  textPrimary: '#121212',
  textSecondary: '#5C5C5A',
  textTertiary: '#767672',
  /** Disabled and decorative only, never readable text. */
  textMuted: '#9A9A96',
  border: '#E2E2DE',
  divider: '#E2E2DE',
  primary: '#121212',
  onPrimary: '#FFFFFF',
  error: '#C8231B',
  errorBg: '#FBE9E7',
  accent: '#D64A00',
  onAccent: '#FFFFFF',
  success: '#11854A',
  warning: '#B26A00',
} as const;

const coreDark = {
  background: '#000000',
  surface: '#1C1C1F',
  card: '#1C1C1F',
  cardHighlight: '#2A2A2E',
  cardHighlightStrong: '#3D3D42',
  textPrimary: '#FFFFFF',
  textSecondary: '#A6A6AC',
  textTertiary: '#8A8A90',
  textMuted: '#5E5E64',
  border: '#2C2C30',
  divider: '#2C2C30',
  primary: '#FFFFFF',
  onPrimary: '#000000',
  error: '#FF6B61',
  errorBg: '#3A1513',
  accent: '#FF6A1A',
  onAccent: '#000000',
  success: '#3DDC84',
  warning: '#FFB020',
} as const;

type Core = { [K in keyof typeof coreLight]: string };

/**
 * Semantic aliases. Meaning still comes from icon + text; colour only adds
 * to it. Status colours follow the status vocabulary (StatusChip draws the shape).
 */
const semantic = (c: Core) => ({
  info: c.accent,
  statusInProgress: c.primary,
  statusConfirmed: c.textPrimary,
  statusCompleted: c.success,
  statusPending: c.textSecondary,
  statusWaiting: c.textSecondary,
  statusCancelled: c.textTertiary,
  statusRejected: c.textTertiary,
});

/**
 * Old token names, kept only so screens compile until each one is restyled.
 * They resolve to monochrome values; delete each name once nothing uses it.
 */
const legacy = (c: Core) => ({
  primaryLight: c.primary,
  primaryDark: c.primary,
  secondary: c.primary,
  secondaryLight: c.primary,
  glowBlue: c.primary,
  glowBlueDim: c.cardHighlight,
  gradientTop: c.background,
  gradientMid: c.background,
  gradientBottom: c.background,
  gridDot: c.background,
  textDisabled: c.textMuted,
  amber: c.warning,
  purple: c.textPrimary,
  pendingAmber: c.textSecondary,
  pendingBackground: c.cardHighlight,
});

const build = (c: Core) => ({ ...c, ...semantic(c), ...legacy(c) });

export const lightColors = build(coreLight);
export const darkColors = build(coreDark);

export type ColorToken = keyof typeof lightColors;
export type ColorScheme = 'light' | 'dark';

export const colors: Record<ColorScheme, Record<ColorToken, string>> = { light: lightColors, dark: darkColors };

/** Service categories. Only the Services screen tiles and service icons use these. */
export const categoryColors = {
  light: {
    maintenance: '#B26A00',
    engine: '#CC4416',
    brakes: '#D02A3B',
    tires: '#5653DB',
    electrical: '#8F7000',
    ac: '#0A7FAD',
    suspension: '#8A3BCC',
    inspection: '#11854A',
  },
  dark: {
    maintenance: '#FFB020',
    engine: '#FF6A3D',
    brakes: '#FF5A67',
    tires: '#8E8CFF',
    electrical: '#FFD43B',
    ac: '#4CC9F0',
    suspension: '#C77DFF',
    inspection: '#3DDC84',
  },
} as const satisfies Record<ColorScheme, Record<string, string>>;

export type ServiceCategory = keyof typeof categoryColors.light;

/** Tailwind/CSS variable name for a token: cardHighlight -> --color-card-highlight. */
export const cssVarName = (token: string) => `--color-${token.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`)}`;

/** "#ECECE9" -> "236 236 233", the form `rgb(var(--x) / <alpha-value>)` needs. */
export const rgbTriplet = (hex: string) =>
  [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16)).join(' ');
