/**
 * Tap-down scale with haptic feedback: the only motion besides sheets and the
 * job tracker. No scale when Reduce Motion is on.
 */
import type { ReactNode } from 'react';
import { Pressable, type PressableProps, type StyleProp, type ViewStyle } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { haptics } from '@/lib/haptics';

export const PressProfile = {
  /** The identity's press: scale 0.98 over 90ms. */
  button: { scaleTo: 0.98, duration: 90, easing: Easing.out(Easing.quad) },
  card: { scaleTo: 0.98, duration: 90, easing: Easing.out(Easing.quad) },
  /** No scale, for informational tiles. */
  stat: { scaleTo: 1, duration: 90, easing: Easing.out(Easing.quad) },
} as const;
export type PressProfileName = keyof typeof PressProfile;

export interface PressScaleProps extends Omit<PressableProps, 'style' | 'children'> {
  children: ReactNode;
  profile?: PressProfileName;
  scaleTo?: number;
  haptic?: boolean;
  style?: StyleProp<ViewStyle>;
  className?: string;
}

const AnimatedPressable = Animated.createAnimatedComponent(Pressable);

export function PressScale({
  children,
  profile = 'button',
  scaleTo,
  haptic = true,
  onPress,
  disabled,
  style,
  className,
  ...rest
}: PressScaleProps) {
  const p = PressProfile[profile];
  const reduceMotion = useReducedMotion();
  const target = reduceMotion ? 1 : (scaleTo ?? p.scaleTo);
  const scale = useSharedValue(1);
  const animated = useAnimatedStyle(() => ({ transform: [{ scale: scale.value }] }));

  return (
    <AnimatedPressable
      accessibilityRole="button"
      disabled={disabled}
      hitSlop={8}
      onPressIn={() => {
        scale.set(withTiming(target, { duration: p.duration, easing: p.easing }));
      }}
      onPressOut={() => {
        scale.set(withTiming(1, { duration: p.duration, easing: p.easing }));
      }}
      onPress={(e) => {
        if (haptic) haptics.light();
        onPress?.(e);
      }}
      style={[animated, style]}
      className={className}
      {...rest}
    >
      {children}
    </AnimatedPressable>
  );
}
