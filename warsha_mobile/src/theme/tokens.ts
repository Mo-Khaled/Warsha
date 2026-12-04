/**
 * Colour tokens, generated from warsha_app/lib/core/theme/app_colors.dart.
 * Hex with alpha is #RRGGBBAA. Single source for NativeWind CSS variables
 * (see ThemeProvider) and for raw colours in SVG and icon props.
 */
export const lightColors = {
  primary: '#0E7C7B',
  primaryLight: '#14B8AA',
  primaryDark: '#0B5E5D',
  secondary: '#EC4899',
  secondaryLight: '#F472B6',
  background: '#F8FAFC',
  surface: '#FFFFFF',
  card: '#FFFFFF',
  cardHighlight: '#F1F5F9',
  textPrimary: '#1E293B',
  textSecondary: '#475569',
  textTertiary: '#64748B',
  textMuted: '#64748B',
  textDisabled: '#94A3B8',
  divider: '#E2E8F0',
  border: '#CBD5E1',
  glowBlue: '#10A399',
  glowBlueDim: '#10A39940',
  gradientTop: '#F8FAFC',
  gradientMid: '#F1F5F9',
  gradientBottom: '#EEFBF9',
  gridDot: '#10A39914',
  shadow: '#0F172A1A',
  success: '#16A34A',
  warning: '#CA8A04',
  error: '#DC2626',
  info: '#10A399',
  amber: '#D97706',
  purple: '#7C3AED',
  pendingAmber: '#D97706',
  pendingBackground: '#B45309',
  statusPending: '#D97706',
  statusConfirmed: '#16A34A',
  statusCancelled: '#DC2626',
  statusRejected: '#DC2626',
  statusCompleted: '#10A399',
  statusInProgress: '#0E7C7B',
  statusWaiting: '#D97706',
} as const;

export const darkColors = {
  primary: '#14B8AA',
  primaryLight: '#5EEAD4',
  primaryDark: '#0F766E',
  secondary: '#EC4899',
  secondaryLight: '#F472B6',
  background: '#0D1117',
  surface: '#161B22',
  card: '#1C2333',
  cardHighlight: '#2D3748',
  textPrimary: '#FFFFFF',
  textSecondary: '#D1D5DB',
  textTertiary: '#9CA3AF',
  textMuted: '#9CA3AF',
  textDisabled: '#4B5563',
  divider: '#30363D',
  border: '#30363D',
  glowBlue: '#2DD4BF',
  glowBlueDim: '#2DD4BF40',
  gradientTop: '#0D1117',
  gradientMid: '#111827',
  gradientBottom: '#0A1615',
  gridDot: '#FFFFFF08',
  shadow: '#00000066',
  success: '#22C55E',
  warning: '#EAB308',
  error: '#EF4444',
  info: '#5EEAD4',
  amber: '#F59E0B',
  purple: '#8B5CF6',
  pendingAmber: '#FBBF24',
  pendingBackground: '#B45309',
  statusPending: '#FBBF24',
  statusConfirmed: '#22C55E',
  statusCancelled: '#EF4444',
  statusRejected: '#EF4444',
  statusCompleted: '#5EEAD4',
  statusInProgress: '#14B8AA',
  statusWaiting: '#FBBF24',
} as const;

export type ColorToken = keyof typeof lightColors;
export type ColorScheme = 'light' | 'dark';

export const colors: Record<ColorScheme, Record<ColorToken, string>> = { light: lightColors, dark: darkColors };

/** Tailwind/CSS variable name for a token: primaryLight -> --color-primary-light. */
export const cssVarName = (token: string) => `--color-${token.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`)}`;
