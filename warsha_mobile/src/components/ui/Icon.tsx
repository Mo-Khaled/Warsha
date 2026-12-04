/**
 * One icon prop for both icon sets while screens move to Phosphor: pass a
 * Phosphor component (`Wrench`) or, for unrestyled screens, a MaterialIcons
 * name ('build'). Directional icons pass `directional` to flip in RTL.
 */
import { createContext, useContext, type ReactNode } from 'react';
import { I18nManager } from 'react-native';
import { MaterialIcons } from '@expo/vector-icons';
import type { IconWeight, PhosphorIcon } from './icons';

export type MaterialIconName = keyof typeof MaterialIcons.glyphMap;
export type AppIcon = PhosphorIcon | MaterialIconName;

const DirectionContext = createContext<boolean | null>(null);

/** Overrides the layout direction for a subtree (the component gallery uses it). */
export function DirectionScope({ rtl, children }: { rtl: boolean; children: ReactNode }) {
  return <DirectionContext.Provider value={rtl}>{children}</DirectionContext.Provider>;
}

export function useIsRTL(): boolean {
  return useContext(DirectionContext) ?? I18nManager.isRTL;
}

export function Icon({
  icon,
  size = 22,
  color,
  weight = 'regular',
  directional = false,
}: {
  icon: AppIcon;
  size?: number;
  color: string;
  weight?: IconWeight;
  /** Back arrows, chevrons and send icons point the other way in RTL. */
  directional?: boolean;
}) {
  const rtl = useIsRTL();
  const mirrored = directional && rtl;
  if (typeof icon === 'string') {
    return <MaterialIcons name={icon} size={size} color={color} style={mirrored ? { transform: [{ scaleX: -1 }] } : undefined} />;
  }
  const P = icon;
  return <P size={size} color={color} weight={weight} mirrored={mirrored} />;
}
