/**
 * Glass toast with an optional action. Errors add a red icon; colour never carries the meaning on
 * its own. Call `toast.show(message)` / `toast.error(message)` from anywhere;
 * <ToastHost /> renders it.
 */
import { useEffect } from 'react';
import { Pressable, View } from 'react-native';
import Animated, { FadeInDown, FadeOutDown, useReducedMotion } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { create } from 'zustand';
import { useTheme } from '@/theme/ThemeProvider';
import { Glass, floatShadow } from './Glass';
import { Icon } from './Icon';
import { CheckCircle, WarningCircle } from './icons';
import { Text } from './Text';

type ToastKind = 'info' | 'success' | 'error';
interface ToastAction {
  label: string;
  onPress: () => void;
}

interface ToastState {
  current: { id: number; message: string; kind: ToastKind; action?: ToastAction } | null;
  show(message: string, kind?: ToastKind, action?: ToastAction): void;
  hide(): void;
}

let nextId = 1;

const useToastStore = create<ToastState>()((set) => ({
  current: null,
  show: (message, kind = 'info', action) => set({ current: { id: nextId++, message, kind, action } }),
  hide: () => set({ current: null }),
}));

export const toast = {
  show: (message: string, kind?: ToastKind, action?: ToastAction) => useToastStore.getState().show(message, kind, action),
  error: (message: string, action?: ToastAction) => useToastStore.getState().show(message, 'error', action),
  success: (message: string) => useToastStore.getState().show(message, 'success'),
};

/** Presentational toast body (the gallery renders it inline). */
export function ToastView({ message, kind = 'info', action, onDismiss }: { message: string; kind?: ToastKind; action?: ToastAction; onDismiss?: () => void }) {
  const { colors, scheme } = useTheme();
  return (
    <View style={[{ borderRadius: 22 }, floatShadow(scheme)]}>
    <Glass radius={22} variant="clear" tint={0.88} style={{ flexDirection: 'row', alignItems: 'center', gap: 12, paddingStart: 16, paddingEnd: action ? 8 : 16, minHeight: 56, paddingVertical: 10 }}>
      {kind !== 'info' ? <Icon icon={kind === 'error' ? WarningCircle : CheckCircle} size={22} color={kind === 'error' ? colors.error : colors.textPrimary} weight="fill" /> : null}
      <Text style={{ flex: 1, color: colors.textPrimary, fontSize: 15, lineHeight: 21 }} onPress={onDismiss}>
        {message}
      </Text>
      {action ? (
        <Pressable
          onPress={() => {
            action.onPress();
            onDismiss?.();
          }}
          accessibilityRole="button"
          hitSlop={6}
          style={{ minHeight: 40, paddingHorizontal: 12, justifyContent: 'center' }}
        >
          <Text weight={700} style={{ color: colors.textPrimary, fontSize: 15 }}>
            {action.label}
          </Text>
        </Pressable>
      ) : null}
    </Glass>
    </View>
  );
}

export function ToastHost() {
  const current = useToastStore((s) => s.current);
  const hide = useToastStore((s) => s.hide);
  const insets = useSafeAreaInsets();
  const reduceMotion = useReducedMotion();

  useEffect(() => {
    if (!current) return;
    const timer = setTimeout(hide, current.action ? 6000 : 4000);
    return () => clearTimeout(timer);
  }, [current, hide]);

  if (!current) return null;
  return (
    <View pointerEvents="box-none" style={{ position: 'absolute', left: 16, right: 16, bottom: insets.bottom + 16 }}>
      <Animated.View
        key={current.id}
        entering={reduceMotion ? undefined : FadeInDown.duration(200)}
        exiting={reduceMotion ? undefined : FadeOutDown.duration(150)}
        accessibilityLiveRegion="polite"
        accessibilityRole="alert"
      >
        <ToastView message={current.message} kind={current.kind} action={current.action} onDismiss={hide} />
      </Animated.View>
    </View>
  );
}
