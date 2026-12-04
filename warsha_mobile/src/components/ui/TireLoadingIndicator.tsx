/**
 * The app's spinner: a rotating tyre. Port of
 * warsha_app/lib/core/widgets/loaders/tire_loading_indicator.dart.
 */
import { useEffect } from 'react';
import Animated, { cancelAnimation, Easing, useAnimatedStyle, useSharedValue, withRepeat, withTiming } from 'react-native-reanimated';
import Svg, { Circle, Line } from 'react-native-svg';
import { useTheme } from '@/theme/ThemeProvider';

export function TireLoadingIndicator({ size = 36, color }: { size?: number; color?: string }) {
  const { colors } = useTheme();
  const c = color ?? colors.glowBlue;
  const rotation = useSharedValue(0);

  useEffect(() => {
    rotation.value = withRepeat(withTiming(360, { duration: 900, easing: Easing.linear }), -1, false);
    return () => cancelAnimation(rotation);
  }, [rotation]);

  const style = useAnimatedStyle(() => ({ transform: [{ rotate: `${rotation.value}deg` }] }));

  const r = size / 2;
  const tread = r * 0.32;
  const spoke = r * 0.16;
  const spokes = Array.from({ length: 5 }, (_, i) => {
    const a = ((2 * Math.PI) / 5) * i;
    return {
      x1: r + Math.cos(a) * r * 0.15,
      y1: r + Math.sin(a) * r * 0.15,
      x2: r + Math.cos(a) * r * 0.55,
      y2: r + Math.sin(a) * r * 0.55,
    };
  });

  return (
    <Animated.View style={[{ width: size, height: size }, style]} accessibilityRole="progressbar">
      <Svg width={size} height={size}>
        <Circle cx={r} cy={r} r={r - tread / 2} stroke={c} strokeWidth={tread} fill="none" />
        {spokes.map((s, i) => (
          <Line key={i} {...s} stroke={c} strokeWidth={spoke} strokeLinecap="round" />
        ))}
        <Circle cx={r} cy={r} r={r * 0.15} fill={c} />
      </Svg>
    </Animated.View>
  );
}
