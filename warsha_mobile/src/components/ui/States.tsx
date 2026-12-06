/**
 * Empty, error, offline and loading states, plus rating stars. Skeletons are
 * static: motion in this identity only ever answers a touch.
 */
import { StyleSheet, View, type DimensionValue } from 'react-native';
import { useTranslation } from 'react-i18next';
import { errorMessage } from '@/lib/errors';
import { haptics } from '@/lib/haptics';
import { useTheme } from '@/theme/ThemeProvider';
import { AppButton } from './AppButton';
import { Icon, type AppIcon, type MaterialIconName } from './Icon';
import { ArrowClockwise, Plugs, Star, StarHalf, WifiSlash } from './icons';
import { PressScale } from './PressScale';
import { IconTile } from './Surfaces';
import { Text } from './Text';

/** Legacy alias: MaterialIcons names still accepted wherever AppIcon is. */
export type IconName = MaterialIconName;

export function EmptyState({
  icon,
  title,
  message,
  actionLabel,
  actionIcon,
  onAction,
}: {
  icon: AppIcon;
  title?: string;
  message: string;
  actionLabel?: string;
  actionIcon?: AppIcon;
  onAction?: () => void;
}) {
  const { colors } = useTheme();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 32, paddingVertical: 40 }}>
      <IconTile icon={icon} size={72} background={colors.card} />
      {title ? (
        <Text variant="title2" style={{ textAlign: 'center', marginTop: 20 }}>
          {title}
        </Text>
      ) : null}
      <Text variant="body" style={{ color: colors.textSecondary, textAlign: 'center', marginTop: title ? 8 : 20 }}>
        {message}
      </Text>
      {actionLabel && onAction ? (
        <View style={{ marginTop: 24, alignSelf: 'stretch' }}>
          <AppButton icon={actionIcon} text={actionLabel} onPress={onAction} />
        </View>
      ) : null}
    </View>
  );
}

export function ErrorView({ error, message, onRetry }: { error?: unknown; message?: string; onRetry?: () => void }) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 32, paddingVertical: 40 }}>
      <View style={{ width: 72, height: 72, borderRadius: 22, borderWidth: 1.5, borderColor: colors.error, alignItems: 'center', justifyContent: 'center' }}>
        <Icon icon={Plugs} size={34} color={colors.error} />
      </View>
      <Text variant="title2" style={{ textAlign: 'center', marginTop: 20 }}>
        {t('somethingWentWrong')}
      </Text>
      <Text variant="body" style={{ color: colors.textSecondary, textAlign: 'center', marginTop: 8 }}>
        {message ?? errorMessage(error, t)}
      </Text>
      {onRetry ? (
        <View style={{ marginTop: 24, alignSelf: 'stretch' }}>
          <AppButton variant="outline" icon={ArrowClockwise} text={t('tryAgain')} onPress={onRetry} />
        </View>
      ) : null}
    </View>
  );
}

/** Inverted pill shown above cached content when the device is offline. */
export function OfflineBanner({ message }: { message?: string }) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  return (
    <View accessibilityRole="alert" className="flex-row items-center" style={{ gap: 10, backgroundColor: colors.primary, borderRadius: 999, paddingHorizontal: 16, paddingVertical: 10 }}>
      <Icon icon={WifiSlash} size={20} color={colors.onPrimary} weight="bold" />
      <Text weight={600} style={{ flex: 1, fontSize: 15, lineHeight: 21, color: colors.onPrimary }}>
        {message ?? t('offlineMessage')}
      </Text>
    </View>
  );
}

/** Static placeholder block. */
export function SkeletonBox({ width = '100%', height, radius = 10 }: { width?: DimensionValue; height: number; radius?: number }) {
  const { colors } = useTheme();
  return <View style={{ width, height, borderRadius: radius, backgroundColor: colors.cardHighlight }} />;
}

/** One grouped card of placeholder rows: a square tile and three lines, like the list rows. */
export function SkeletonList({ count = 4 }: { count?: number; height?: number }) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  return (
    <View
      style={{ backgroundColor: colors.card, borderRadius: 22, paddingHorizontal: 16 }}
      accessible
      accessibilityLabel={t('loading')}
      accessibilityState={{ busy: true }}
    >
      {Array.from({ length: count }, (_, i) => (
        <View
          key={i}
          className="flex-row items-center"
          style={{ gap: 14, paddingVertical: 14, borderTopWidth: i ? StyleSheet.hairlineWidth : 0, borderTopColor: colors.divider }}
        >
          <SkeletonBox width={64} height={64} radius={16} />
          <View style={{ flex: 1, gap: 8 }}>
            <SkeletonBox width="70%" height={14} radius={7} />
            <SkeletonBox width="48%" height={11} radius={6} />
            <SkeletonBox width="34%" height={11} radius={6} />
          </View>
        </View>
      ))}
    </View>
  );
}

export function RatingStars({ rating, size = 18 }: { rating: number; size?: number }) {
  const { colors } = useTheme();
  return (
    <View className="flex-row" style={{ gap: 2, direction: 'ltr' }} accessible accessibilityLabel={`${rating.toFixed(1)} / 5`}>
      {Array.from({ length: 5 }, (_, i) => {
        const full = i < Math.floor(rating);
        const half = !full && i < rating;
        return <Icon key={i} icon={half ? StarHalf : Star} size={size} color={full || half ? colors.warning : colors.cardHighlightStrong} weight="fill" />;
      })}
    </View>
  );
}

/** Tappable 1–5 star input (review screen). */
export function RatingInput({ value, onChange, size = 40 }: { value: number; onChange: (v: number) => void; size?: number }) {
  const { colors } = useTheme();
  return (
    <View accessibilityRole="adjustable" accessibilityValue={{ min: 0, max: 5, now: value }} className="flex-row justify-center" style={{ gap: 8 }}>
      {Array.from({ length: 5 }, (_, i) => (
        <PressScale
          key={i}
          haptic={false}
          accessibilityLabel={`${i + 1} / 5`}
          accessibilityState={{ selected: i < value }}
          onPress={() => {
            haptics.selection();
            onChange(i + 1);
          }}
          style={{ padding: 4 }}
        >
          <Icon icon={Star} size={size} color={i < value ? colors.warning : colors.cardHighlightStrong} weight="fill" />
        </PressScale>
      ))}
    </View>
  );
}

/** Legacy name: a plain icon tile now (no gradient). */
export function DuotoneIconBadge({ icon, color, size = 44, iconScale: _iconScale }: { icon: AppIcon; color: string; size?: number; iconScale?: number }) {
  return <IconTile icon={icon} size={size} color={color} />;
}

/** Small outlined action (approve / reject rows). `color` tints border and label. */
export function ActionButton({ label, color, onPress, disabled }: { label: string; color: string; onPress: () => void; disabled?: boolean }) {
  return (
    <PressScale
      onPress={onPress}
      disabled={disabled}
      accessibilityLabel={label}
      style={{
        flex: 1,
        height: 44,
        borderRadius: 22,
        borderWidth: 1.5,
        borderColor: color,
        alignItems: 'center',
        justifyContent: 'center',
        opacity: disabled ? 0.4 : 1,
      }}
    >
      <Text weight={600} style={{ color, fontSize: 15 }}>
        {label}
      </Text>
    </PressScale>
  );
}
