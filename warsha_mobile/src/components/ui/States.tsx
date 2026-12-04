/**
 * Ports of empty_state.dart, error_view.dart, skeleton_loader.dart,
 * section_header.dart, rating_stars.dart, duotone_icon_badge.dart and
 * action_button.dart from warsha_app/lib/core/widgets.
 */
import { useEffect } from 'react';
import { View, type DimensionValue } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withRepeat, withTiming } from 'react-native-reanimated';
import { LinearGradient } from 'expo-linear-gradient';
import { MaterialIcons } from '@expo/vector-icons';
import { useTranslation } from 'react-i18next';
import { errorMessage } from '@/lib/errors';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { AppButton } from './AppButton';
import { PressScale } from './PressScale';
import { Text } from './Text';

export type IconName = keyof typeof MaterialIcons.glyphMap;

export function EmptyState({
  icon,
  message,
  actionLabel,
  onAction,
}: {
  icon: IconName;
  message: string;
  actionLabel?: string;
  onAction?: () => void;
}) {
  const { colors } = useTheme();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24 }}>
      <MaterialIcons name={icon} size={64} color={colors.textSecondary} />
      <Text style={{ color: colors.textSecondary, textAlign: 'center', marginTop: 16, fontSize: 16 }}>{message}</Text>
      {actionLabel && onAction ? (
        <View style={{ marginTop: 16, minWidth: 180 }}>
          <AppButton text={actionLabel} onPress={onAction} />
        </View>
      ) : null}
    </View>
  );
}

export function ErrorView({ error, message, onRetry }: { error?: unknown; message?: string; onRetry?: () => void }) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24 }}>
      <MaterialIcons name="error-outline" size={64} color={colors.error} />
      <Text style={{ color: colors.textSecondary, textAlign: 'center', marginTop: 16, fontSize: 16 }}>
        {message ?? errorMessage(error, t)}
      </Text>
      {onRetry ? (
        <View style={{ marginTop: 16, minWidth: 160 }}>
          <AppButton outlined icon="refresh" text={t('retry')} onPress={onRetry} />
        </View>
      ) : null}
    </View>
  );
}

/** Shimmering placeholder block (Flutter used the shimmer package). */
export function SkeletonBox({ width = '100%', height, radius = 12 }: { width?: DimensionValue; height: number; radius?: number }) {
  const { colors } = useTheme();
  const progress = useSharedValue(0.55);
  useEffect(() => {
    progress.set(withRepeat(withTiming(1, { duration: 900 }), -1, true));
  }, [progress]);
  const style = useAnimatedStyle(() => ({ opacity: progress.get() }));
  return (
    <Animated.View style={[{ width, height, borderRadius: radius, backgroundColor: colors.cardHighlight }, style]} />
  );
}

export function SkeletonList({ count = 5, height = 76 }: { count?: number; height?: number }) {
  return (
    <View style={{ gap: 12 }}>
      {Array.from({ length: count }, (_, i) => (
        <SkeletonBox key={i} height={height} radius={20} />
      ))}
    </View>
  );
}

export function SectionHeader({ label }: { label: string }) {
  const { colors } = useTheme();
  return (
    <Text weight={700} style={{ color: colors.textTertiary, fontSize: 11, letterSpacing: 1 }}>
      {label.toUpperCase()}
    </Text>
  );
}

export function RatingStars({ rating, size = 18 }: { rating: number; size?: number }) {
  const { colors } = useTheme();
  return (
    <View className="flex-row" accessibilityLabel={`${rating.toFixed(1)} / 5`}>
      {Array.from({ length: 5 }, (_, i) => (
        <MaterialIcons
          key={i}
          name={i < Math.floor(rating) ? 'star' : i < rating ? 'star-half' : 'star-border'}
          size={size}
          color={colors.warning}
        />
      ))}
    </View>
  );
}

export function DuotoneIconBadge({ icon, color, size = 44, iconScale = 0.5 }: { icon: IconName; color: string; size?: number; iconScale?: number }) {
  return (
    <LinearGradient
      colors={[withAlpha(color, 0.22), withAlpha(color, 0.08)]}
      start={{ x: 0, y: 0 }}
      end={{ x: 1, y: 1 }}
      style={{
        width: size,
        height: size,
        borderRadius: size * 0.32,
        borderWidth: 1,
        borderColor: withAlpha(color, 0.18),
        alignItems: 'center',
        justifyContent: 'center',
      }}
    >
      <MaterialIcons name={icon} size={size * iconScale} color={color} />
    </LinearGradient>
  );
}

export function ActionButton({ label, color, onPress, disabled }: { label: string; color: string; onPress: () => void; disabled?: boolean }) {
  return (
    <PressScale
      onPress={onPress}
      disabled={disabled}
      accessibilityLabel={label}
      style={{
        flex: 1,
        height: 48,
        borderRadius: 10,
        backgroundColor: withAlpha(color, 0.12),
        borderWidth: 1,
        borderColor: withAlpha(color, 0.4),
        alignItems: 'center',
        justifyContent: 'center',
        opacity: disabled ? 0.5 : 1,
      }}
    >
      <Text weight={700} style={{ color, fontSize: 13 }}>
        {label}
      </Text>
    </PressScale>
  );
}

export function NotificationBell({ unreadCount, onPress }: { unreadCount: number; onPress: () => void }) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  return (
    <PressScale onPress={onPress} scaleTo={0.88} accessibilityLabel={t('notifications')} style={{ width: 44, height: 44, alignItems: 'center', justifyContent: 'center' }}>
      <MaterialIcons name="notifications-none" size={22} color={colors.textPrimary} />
      {unreadCount > 0 ? (
        <View
          style={{
            position: 'absolute',
            top: 8,
            end: 9,
            width: 10,
            height: 10,
            borderRadius: 5,
            backgroundColor: colors.error,
            borderWidth: 1.5,
            borderColor: colors.background,
          }}
        />
      ) : null}
    </PressScale>
  );
}
