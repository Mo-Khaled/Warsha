/**
 * Bottom sheet (radius 28, grabber, slides up over 240ms ease-out; instant
 * with Reduce Motion) and a promise-based confirmation sheet:
 *
 *   if (await confirmSheet({ title, message, confirmLabel, destructive: true })) …
 *
 * <ConfirmSheetHost /> is mounted once in the root layout.
 */
import { useEffect, useState, type ReactNode } from 'react';
import { Modal, Pressable, StyleSheet, View, useWindowDimensions } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTranslation } from 'react-i18next';
import { create } from 'zustand';
import { useTheme } from '@/theme/ThemeProvider';
import { AppButton } from './AppButton';
import { Glass } from './Glass';
import { Text } from './Text';

const DURATION = 240;

export interface BottomSheetProps {
  visible: boolean;
  onClose: () => void;
  title?: string;
  children: ReactNode;
  /** Max height as a fraction of the window. */
  maxHeight?: number;
  /** Skip the horizontal padding (lists that draw their own rows). */
  flush?: boolean;
}

export function BottomSheet({ visible, onClose, title, children, maxHeight = 0.85, flush }: BottomSheetProps) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  const insets = useSafeAreaInsets();
  const { height } = useWindowDimensions();
  const reduceMotion = useReducedMotion();
  const [mounted, setMounted] = useState(visible);
  const progress = useSharedValue(0);

  // Mount as soon as it opens (render-time update, not an effect).
  if (visible && !mounted) setMounted(true);

  useEffect(() => {
    if (!mounted) return;
    const target = visible ? 1 : 0;
    const duration = reduceMotion ? 0 : DURATION;
    progress.set(withTiming(target, { duration, easing: visible ? Easing.out(Easing.cubic) : Easing.in(Easing.cubic) }));
    if (!visible) {
      const timer = setTimeout(() => setMounted(false), duration);
      return () => clearTimeout(timer);
    }
  }, [visible, mounted, progress, reduceMotion]);

  const backdrop = useAnimatedStyle(() => ({ opacity: progress.get() * 0.45 }));
  const sheet = useAnimatedStyle(() => ({ transform: [{ translateY: (1 - progress.get()) * height }] }));

  if (!mounted) return null;
  return (
    <Modal visible transparent animationType="none" statusBarTranslucent onRequestClose={onClose}>
      <Animated.View style={[StyleSheet.absoluteFill, { backgroundColor: '#000' }, backdrop]} />
      <Pressable style={StyleSheet.absoluteFill} onPress={onClose} accessibilityRole="button" accessibilityLabel={t('close')} />
      <Animated.View
        accessibilityViewIsModal
        style={[
          {
            position: 'absolute',
            left: 0,
            right: 0,
            bottom: 0,
            maxHeight: height * maxHeight,
            shadowColor: '#000',
            shadowOpacity: 0.18,
            shadowRadius: 24,
            shadowOffset: { width: 0, height: -6 },
            elevation: 16,
          },
          sheet,
        ]}
      >
        <Glass radius={28} variant="clear" tint={0.92} style={{ borderBottomLeftRadius: 0, borderBottomRightRadius: 0, paddingBottom: Math.max(insets.bottom, 20), flexShrink: 1 }}>
        <View style={{ alignItems: 'center', paddingTop: 10, paddingBottom: 6 }}>
          <View style={{ width: 40, height: 5, borderRadius: 3, backgroundColor: colors.cardHighlightStrong }} />
        </View>
        {title ? (
          <Text accessibilityRole="header" variant="title2" style={{ paddingHorizontal: 24, paddingTop: 10, paddingBottom: 6 }}>
            {title}
          </Text>
        ) : null}
        <View style={{ paddingHorizontal: flush ? 0 : 24, flexShrink: 1 }}>{children}</View>
        </Glass>
      </Animated.View>
    </Modal>
  );
}

// ── Confirmation ─────────────────────────────────────────────────────────

export interface ConfirmOptions {
  title: string;
  message?: string;
  confirmLabel: string;
  cancelLabel?: string;
  /** Red outlined confirm button, for actions that can't be undone. */
  destructive?: boolean;
}

interface ConfirmState {
  request: (ConfirmOptions & { resolve: (ok: boolean) => void }) | null;
  visible: boolean;
}

const useConfirmStore = create<ConfirmState>()(() => ({ request: null, visible: false }));

export function confirmSheet(options: ConfirmOptions): Promise<boolean> {
  return new Promise((resolve) => {
    useConfirmStore.getState().request?.resolve(false);
    useConfirmStore.setState({ request: { ...options, resolve }, visible: true });
  });
}

function settle(ok: boolean) {
  const { request } = useConfirmStore.getState();
  request?.resolve(ok);
  // Keep the request (for the closing animation) but stop it resolving twice.
  useConfirmStore.setState({ visible: false, request: request ? { ...request, resolve: () => undefined } : null });
}

export function ConfirmSheetHost() {
  const { request, visible } = useConfirmStore();
  const { t } = useTranslation();
  const { colors } = useTheme();
  if (!request) return null;
  return (
    <BottomSheet visible={visible} onClose={() => settle(false)} title={request.title}>
      {request.message ? (
        <Text variant="body" style={{ color: colors.textSecondary, marginBottom: 4 }}>
          {request.message}
        </Text>
      ) : null}
      <View style={{ gap: 10, marginTop: 20 }}>
        <AppButton text={request.confirmLabel} variant={request.destructive ? 'destructive' : 'primary'} onPress={() => settle(true)} />
        <AppButton text={request.cancelLabel ?? t('goBack')} variant="neutral" onPress={() => settle(false)} />
      </View>
    </BottomSheet>
  );
}
