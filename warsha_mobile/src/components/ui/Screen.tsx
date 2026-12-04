/**
 * Standard screen shell: plain background, optional top bar (round back
 * button, centred title, round actions). Pass `scroll` for forms; it also
 * avoids the keyboard. `footer` (BottomActionBar) floats over the bottom of
 * the content, which scrolls under its glass.
 */
import { useState, type ReactNode } from 'react';
import { KeyboardAvoidingView, Platform, ScrollView, StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTheme } from '@/theme/ThemeProvider';
import { TopBar } from './Surfaces';

/** Legacy name: the gradient and dot grid are gone; this paints the plain background. */
export function GradientBackground() {
  const { colors } = useTheme();
  return <View pointerEvents="none" style={[StyleSheet.absoluteFill, { backgroundColor: colors.background }]} />;
}

export interface ScreenProps {
  title?: string;
  showBack?: boolean;
  onBack?: () => void;
  actions?: ReactNode;
  scroll?: boolean;
  children: ReactNode;
  footer?: ReactNode;
  /** Padding around the content, in px. Default 0 (screens lay out their own). */
  padding?: number;
}

export function Screen({ title, showBack = true, onBack, actions, scroll = false, padding = 0, footer, children }: ScreenProps) {
  const insets = useSafeAreaInsets();
  const { colors } = useTheme();
  const hasBar = title != null || showBack || actions != null;
  // The footer floats over the content (glass), so the content pads by its height.
  const [footerHeight, setFooterHeight] = useState(0);
  const bottom = footer ? footerHeight : insets.bottom;

  const body = scroll ? (
    <ScrollView
      keyboardShouldPersistTaps="handled"
      contentContainerStyle={{ flexGrow: 1, padding, paddingBottom: padding + bottom }}
      showsVerticalScrollIndicator={false}
    >
      {children}
    </ScrollView>
  ) : (
    <View style={{ flex: 1, padding, paddingBottom: padding + (footer ? footerHeight : 0) }}>{children}</View>
  );

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      {hasBar ? <TopBar title={title} showBack={showBack} onBack={onBack} actions={actions} /> : null}
      <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        {body}
        {footer ? (
          <View style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }} onLayout={(e) => setFooterHeight(e.nativeEvent.layout.height)}>
            {footer}
          </View>
        ) : null}
      </KeyboardAvoidingView>
    </View>
  );
}
