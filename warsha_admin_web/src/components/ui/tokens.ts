import type { CSSProperties } from 'react';

export const C = {
  bg:          '#F5F5F5',
  surface:     '#FFFFFF',
  border:      '#E5E7EB',
  borderLight: '#F3F4F6',
  text:        '#1A1A1A',
  textSecond:  '#6B7280',
  textMuted:   '#9CA3AF',
  textDisabled:'#D1D5DB',
  accent:      '#2563EB',
  accentBg:    '#EFF4FF',
  success:     '#22C55E',
  successBg:   '#ECFDF3',
  warning:     '#F59E0B',
  warningBg:   '#FFFBEB',
  error:       '#EF4444',
  errorBg:     '#FEF2F2',
  shadow:      '0 1px 3px rgba(0,0,0,0.08)',
  shadowMd:    '0 4px 16px rgba(0,0,0,0.12)',
  shadowLg:    '0 20px 60px rgba(0,0,0,0.22)',
} as const;

export const TH: CSSProperties = {
  color:          C.textSecond,
  fontSize:       12,
  fontWeight:     500,
  textTransform:  'uppercase',
  letterSpacing:  '0.05em',
  textAlign:      'left',
};
