/**
 * Standard screen shell. Port of warsha_app/lib/core/widgets/dark_scaffold.dart:
 * theme gradient + dot grid background, optional top bar with back button,
 * title and actions. Pass `scroll` for forms; it also avoids the keyboard.
 */
import type { ReactNode } from 'react';
import { I18nManager, KeyboardAvoidingView, Platform, ScrollView, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { router } from 'expo-router';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import Svg, { Circle, Defs, Pattern, Rect } from 'react-native-svg';
import { useTheme } from '@/theme/ThemeProvider';
import { PressScale } from './PressScale';
import { Text } from './Text';

export function GradientBackground() {
  const { colors } = useTheme();
  return (
    <>
      <LinearGradient
        colors={[colors.gradientTop, colors.gradientMid, colors.gradientBottom]}
        style={StyleSheet.absoluteFill}
      />
      <Svg style={StyleSheet.absoluteFill} pointerEvents="none">
        <Defs>
          <Pattern id="dots" width={24} height={24} patternUnits="userSpaceOnUse">
            <Circle cx={0.8} cy={0.8} r={0.8} fill={colors.gridDot} />
          </Pattern>
        </Defs>
        <Rect width="100%" height="100%" fill="url(#dots)" />
      </Svg>
    </>
  );
}

export function BackButton({ onPress }: { onPress?: () => void }) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  return (
    <PressScale
      onPress={onPress ?? (() => (router.canGoBack() ? router.back() : undefined))}
      accessibilityLabel={t('back')}
      style={{ width: 48, height: 48, alignItems: 'center', justifyContent: 'center' }}
    >
      {/* Icons don't mirror on their own; point the arrow toward "back" in RTL. */}
      <MaterialIcons
        name="arrow-back-ios-new"
        size={20}
        color={colors.textPrimary}
        style={{ transform: [{ scaleX: I18nManager.isRTL ? -1 : 1 }] }}
      />
    </PressScale>
  );
}

export interface ScreenProps {
  title?: string;
  showBack?: boolean;
  onBack?: () => void;
  actions?: ReactNode;
  scroll?: boolean;
  children: ReactNode;
  /** Padding around the content, in px. Default 0 (screens lay out their own). */
  padding?: number;
}

export function Screen({ title, showBack = true, onBack, actions, scroll = false, padding = 0, children }: ScreenProps) {
  const insets = useSafeAreaInsets();
  const hasBar = title != null || showBack || actions != null;

  const body = scroll ? (
    <ScrollView
      keyboardShouldPersistTaps="handled"
      contentContainerStyle={{ flexGrow: 1, padding, paddingBottom: padding + insets.bottom }}
      showsVerticalScrollIndicator={false}
    >
      {children}
    </ScrollView>
  ) : (
    <View style={{ flex: 1, padding }}>{children}</View>
  );

  return (
    <View style={{ flex: 1 }}>
      <GradientBackground />
      <View style={{ flex: 1, paddingTop: insets.top }}>
        {hasBar ? (
          <View className="flex-row items-center px-2 py-1.5">
            {showBack ? <BackButton onPress={onBack} /> : <View style={{ width: 48 }} />}
            <View className="flex-1 items-center">
              {title ? (
                <Text variant="titleLarge" weight={800} numberOfLines={1}>
                  {title}
                </Text>
              ) : null}
            </View>
            {actions ? <View className="flex-row items-center">{actions}</View> : <View style={{ width: 48 }} />}
          </View>
        ) : null}
        <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
          {body}
        </KeyboardAvoidingView>
      </View>
    </View>
  );
}
