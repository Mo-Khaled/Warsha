/**
 * Tap-down scale with haptic feedback. Port of
 * warsha_app/lib/core/widgets/animations/press_scale.dart, same press profiles.
 */
import type { ReactNode } from 'react';
import { Pressable, type PressableProps, type StyleProp, type ViewStyle } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { haptics } from '@/lib/haptics';

export const PressProfile = {
  /** Snappy, for things you act on (buttons, the AI button). */
  button: { scaleTo: 0.97, duration: 90, easing: Easing.out(Easing.quad) },
  /** Barely there, for things you navigate to. */
  card: { scaleTo: 0.985, duration: 140, easing: Easing.out(Easing.cubic) },
  /** No scale, for informational tiles. */
  stat: { scaleTo: 1, duration: 100, easing: Easing.out(Easing.quad) },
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
  const target = scaleTo ?? p.scaleTo;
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
