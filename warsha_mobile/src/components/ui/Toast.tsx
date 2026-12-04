/**
 * Floating snackbar, replacing Flutter's ScaffoldMessenger SnackBars.
 * Call `toast.show(message, 'error')` from anywhere; <ToastHost /> renders it.
 */
import { useEffect } from 'react';
import { View } from 'react-native';
import Animated, { FadeInDown, FadeOutDown } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { create } from 'zustand';
import { useTheme } from '@/theme/ThemeProvider';
import { Text } from './Text';

type ToastKind = 'info' | 'success' | 'error';

interface ToastState {
  current: { id: number; message: string; kind: ToastKind } | null;
  show(message: string, kind?: ToastKind): void;
  hide(): void;
}

let nextId = 1;

const useToastStore = create<ToastState>()((set) => ({
  current: null,
  show: (message, kind = 'info') => set({ current: { id: nextId++, message, kind } }),
  hide: () => set({ current: null }),
}));

export const toast = {
  show: (message: string, kind?: ToastKind) => useToastStore.getState().show(message, kind),
  error: (message: string) => useToastStore.getState().show(message, 'error'),
  success: (message: string) => useToastStore.getState().show(message, 'success'),
};

export function ToastHost() {
  const current = useToastStore((s) => s.current);
  const hide = useToastStore((s) => s.hide);
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();

  useEffect(() => {
    if (!current) return;
    const timer = setTimeout(hide, 4000);
    return () => clearTimeout(timer);
  }, [current, hide]);

  if (!current) return null;
  const bg = current.kind === 'error' ? colors.error : current.kind === 'success' ? colors.success : colors.card;
  const fg = current.kind === 'info' ? colors.textPrimary : '#FFFFFF';

  return (
    <View pointerEvents="box-none" style={{ position: 'absolute', left: 16, right: 16, bottom: insets.bottom + 16 }}>
      <Animated.View
        key={current.id}
        entering={FadeInDown.duration(200)}
        exiting={FadeOutDown.duration(150)}
        accessibilityLiveRegion="polite"
        accessibilityRole="alert"
        style={{ backgroundColor: bg, borderRadius: 8, paddingHorizontal: 16, paddingVertical: 14, elevation: 6 }}
      >
        <Text style={{ color: fg }} onPress={hide}>
          {current.message}
        </Text>
      </Animated.View>
    </View>
  );
}
