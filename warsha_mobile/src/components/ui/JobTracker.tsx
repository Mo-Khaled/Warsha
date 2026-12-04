/**
 * Vertical job tracker. Done steps are green (tinted circle, green icon and
 * connector), the current step is solid primary, future steps are card-highlight with a tertiary
 * icon. When the current step advances, the fill animates over 400ms with a
 * light haptic (instant with Reduce Motion).
 */
import { useEffect, useRef, type ReactNode } from 'react';
import { View } from 'react-native';
import Animated, { interpolateColor, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { haptics } from '@/lib/haptics';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { Icon, type AppIcon } from './Icon';
import { Text } from './Text';

export interface TrackerStep {
  key: string;
  title: string;
  subtitle?: string;
  icon: AppIcon;
  /** Extra content under the current step (technician note, photos). */
  detail?: ReactNode;
}

const DOT = 44;

/** 0 = future, 1 = current, 2 = done. */
function stateOf(i: number, current: number) {
  return i < current ? 2 : i === current ? 1 : 0;
}

function StepDot({ icon, state }: { icon: AppIcon; state: number }) {
  const { colors } = useTheme();
  const doneFill = withAlpha(colors.success, 0.18);
  const reduceMotion = useReducedMotion();
  const v = useSharedValue(state);
  useEffect(() => {
    v.set(reduceMotion ? state : withTiming(state, { duration: 400 }));
  }, [state, v, reduceMotion]);
  const style = useAnimatedStyle(() => ({
    backgroundColor: interpolateColor(v.get(), [0, 1, 2], [colors.cardHighlight, colors.primary, doneFill]),
  }));
  const fg = state === 1 ? colors.onPrimary : state === 2 ? colors.success : colors.textTertiary;
  return (
    <Animated.View style={[{ width: DOT, height: DOT, borderRadius: DOT / 2, alignItems: 'center', justifyContent: 'center' }, style]}>
      <Icon icon={icon} size={21} color={fg} weight={state === 1 ? 'fill' : 'regular'} />
    </Animated.View>
  );
}

export function JobTracker({ steps, current }: { steps: TrackerStep[]; current: number }) {
  const { colors } = useTheme();
  const previous = useRef(current);
  useEffect(() => {
    if (current > previous.current) haptics.light();
    previous.current = current;
  }, [current]);

  return (
    <View accessibilityRole="list">
      {steps.map((step, i) => {
        const state = stateOf(i, current);
        const last = i === steps.length - 1;
        return (
          <View
            key={step.key}
            accessible
            accessibilityLabel={[step.title, step.subtitle].filter(Boolean).join(', ')}
            accessibilityState={{ selected: state === 1, disabled: state === 0 }}
            style={{ flexDirection: 'row', gap: 14 }}
          >
            <View style={{ alignItems: 'center' }}>
              <StepDot icon={step.icon} state={state} />
              {!last ? (
                <View style={{ width: 3, flex: 1, minHeight: 14, marginVertical: 4, borderRadius: 2, backgroundColor: state === 2 ? withAlpha(colors.success, 0.45) : colors.cardHighlight }} />
              ) : null}
            </View>
            <View style={{ flex: 1, paddingTop: 2, paddingBottom: last ? 0 : 16 }}>
              <Text variant="headline" weight={700} style={{ fontSize: 18, color: state === 0 ? colors.textTertiary : colors.textPrimary }}>
                {step.title}
              </Text>
              {step.subtitle ? <Text style={{ color: colors.textSecondary, fontSize: 15, lineHeight: 21 }}>{step.subtitle}</Text> : null}
              {state === 1 && step.detail ? <View style={{ marginTop: 12 }}>{step.detail}</View> : null}
            </View>
          </View>
        );
      })}
    </View>
  );
}

/** Thin segmented progress for multi-step forms (booking, setup). */
export function StepBar({ total, current }: { total: number; current: number }) {
  const { colors } = useTheme();
  return (
    <View accessibilityRole="progressbar" accessibilityValue={{ min: 1, max: total, now: current + 1 }} style={{ flexDirection: 'row', gap: 6 }}>
      {Array.from({ length: total }, (_, i) => (
        <View key={i} style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: i <= current ? colors.primary : colors.cardHighlight }} />
      ))}
    </View>
  );
}
