/**
 * Raised content surfaces (cards, list groups, segmented tracks). Light mode
 * lifts a white card off the warm grey page with a soft two-step shadow; dark
 * mode can't show shadows on black, so the card gets a faint light edge.
 */
import { StyleSheet, type ViewStyle } from 'react-native';
import type { ColorScheme } from './tokens';

export function raised(scheme: ColorScheme, level: 'card' | 'control' = 'card'): ViewStyle {
  if (scheme === 'dark') {
    return { borderWidth: StyleSheet.hairlineWidth * 2, borderColor: 'rgba(255,255,255,0.08)' };
  }
  return level === 'card'
    ? { shadowColor: '#000', shadowOpacity: 0.07, shadowRadius: 14, shadowOffset: { width: 0, height: 4 }, elevation: 3 }
    : { shadowColor: '#000', shadowOpacity: 0.06, shadowRadius: 6, shadowOffset: { width: 0, height: 2 }, elevation: 2 };
}
