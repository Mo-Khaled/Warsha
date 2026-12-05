/**
 * Selection controls and chips from the identity: segmented control, filter
 * pill, toggle, status chip and the generic badge they are built on.
 * Selected states are solid primary; no colour carries meaning on its own.
 */
import { useEffect } from 'react';
import { Pressable, ScrollView, View } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { useTranslation } from 'react-i18next';
import { haptics } from '@/lib/haptics';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';
import { withAlpha } from '@/theme/color';
import { Icon, useIsRTL, type AppIcon } from './Icon';
import {
  Check,
  CheckCircle,
  Circle as CircleIcon,
  Clock,
  HourglassMedium,
  PauseCircle,
  Prohibit,
  SealCheck,
  Wrench,
  X,
} from './icons';
import { PressScale } from './PressScale';
import { Text } from './Text';

// ── Segmented control ────────────────────────────────────────────────────

/** Two to four options; the selected one is a solid primary pill. */
export function SegmentedControl<K extends string>({
  options,
  value,
  onChange,
}: {
  options: readonly (readonly [K, string])[];
  value: K;
  onChange: (value: K) => void;
}) {
  const { colors, scheme } = useTheme();
  return (
    <View accessibilityRole="radiogroup" className="flex-row" style={[{ backgroundColor: colors.card, borderRadius: 999, padding: 4 }, raised(scheme, 'control')]}>
      {options.map(([key, label]) => {
        const active = key === value;
        return (
          <Pressable
            key={key}
            onPress={() => {
              if (!active) haptics.selection();
              onChange(key);
            }}
            accessibilityRole="radio"
            accessibilityState={{ selected: active }}
            style={{ flex: 1, minHeight: 40, borderRadius: 999, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 8, backgroundColor: active ? colors.primary : 'transparent' }}
          >
            <Text weight={600} numberOfLines={1} style={{ fontSize: 16, color: active ? colors.onPrimary : colors.textSecondary }}>
              {label}
            </Text>
          </Pressable>
        );
      })}
    </View>
  );
}

/** Legacy name and signature (string keys). */
export function Segmented({ options, value, onChange }: { options: [string, string][]; value: string; onChange: (v: string) => void }) {
  return <SegmentedControl options={options} value={value} onChange={onChange} />;
}

// ── Filter pill ──────────────────────────────────────────────────────────

export function FilterPill({ label, selected, onPress, icon }: { label: string; selected?: boolean; onPress?: () => void; icon?: AppIcon }) {
  const { colors, scheme } = useTheme();
  const fg = selected ? colors.onPrimary : colors.textPrimary;
  return (
    <PressScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityState={{ selected: !!selected }}
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        gap: 6,
        minHeight: 40,
        paddingHorizontal: 18,
        borderRadius: 999,
        backgroundColor: selected ? colors.primary : colors.card,
        ...(selected ? null : raised(scheme, 'control')),
      }}
    >
      {icon ? <Icon icon={icon} size={16} color={fg} weight="bold" /> : null}
      <Text weight={500} style={{ fontSize: 16, color: fg }}>
        {label}
      </Text>
    </PressScale>
  );
}

/** Legacy name for FilterPill. */
export const Chip = FilterPill;

/** A horizontally scrolling row of filter pills, bleeding to the screen edges. */
export function FilterRow({ children, inset = 20 }: { children: React.ReactNode; inset?: number }) {
  return (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginHorizontal: -inset }} contentContainerStyle={{ paddingHorizontal: inset, gap: 8 }}>
      {children}
    </ScrollView>
  );
}

// ── Toggle ───────────────────────────────────────────────────────────────

const TRACK_W = 51;
const TRACK_H = 31;
const THUMB = 27;

/** On = green track (as on iOS); off = light track. White thumb. */
export function Toggle({ value, onChange, disabled, accessibilityLabel }: { value: boolean; onChange: (v: boolean) => void; disabled?: boolean; accessibilityLabel?: string }) {
  const { colors } = useTheme();
  const rtl = useIsRTL();
  const reduceMotion = useReducedMotion();
  const progress = useSharedValue(value ? 1 : 0);

  useEffect(() => {
    progress.set(reduceMotion ? (value ? 1 : 0) : withTiming(value ? 1 : 0, { duration: 160, easing: Easing.out(Easing.quad) }));
  }, [value, progress, reduceMotion]);

  const travel = TRACK_W - THUMB - 4;
  const thumbStyle = useAnimatedStyle(() => ({ transform: [{ translateX: progress.get() * travel * (rtl ? -1 : 1) }] }));

  return (
    <Pressable
      onPress={() => {
        haptics.selection();
        onChange(!value);
      }}
      disabled={disabled}
      hitSlop={8}
      accessibilityRole="switch"
      accessibilityLabel={accessibilityLabel}
      accessibilityState={{ checked: value, disabled: !!disabled }}
      style={{
        width: TRACK_W,
        height: TRACK_H,
        borderRadius: TRACK_H / 2,
        backgroundColor: value ? colors.success : colors.cardHighlightStrong,
        opacity: disabled ? 0.4 : 1,
        justifyContent: 'center',
        paddingHorizontal: 2,
      }}
    >
      <Animated.View
        style={[
          {
            width: THUMB,
            height: THUMB,
            borderRadius: THUMB / 2,
            backgroundColor: '#FFFFFF',
            shadowColor: '#000',
            shadowOpacity: 0.15,
            shadowRadius: 3,
            shadowOffset: { width: 0, height: 2 },
            elevation: 2,
          },
          thumbStyle,
        ]}
      />
    </Pressable>
  );
}

// ── Badge and status chip ────────────────────────────────────────────────

/**
 * solid = primary fill; outline = 1.5px text-primary border; dashed = 1.5px
 * dashed text-tertiary border; filled = card-highlight fill; success = green
 * tint (finished states); muted = divider border with tertiary text.
 */
export type BadgeTone = 'solid' | 'outline' | 'dashed' | 'filled' | 'success' | 'muted';

export function Badge({ label, tone = 'outline', icon, size = 'default' }: { label: string; tone?: BadgeTone; icon?: AppIcon; size?: 'small' | 'default' }) {
  const { colors } = useTheme();
  const fg = {
    solid: colors.onPrimary,
    outline: colors.textPrimary,
    dashed: colors.textSecondary,
    filled: colors.textPrimary,
    success: colors.success,
    muted: colors.textTertiary,
  }[tone];
  const small = size === 'small';
  return (
    <View
      accessible
      accessibilityLabel={label}
      style={{
        flexDirection: 'row',
        alignItems: 'center',
        alignSelf: 'flex-start',
        gap: 5,
        minHeight: small ? 24 : 32,
        paddingHorizontal: small ? 9 : 12,
        borderRadius: 999,
        backgroundColor: tone === 'solid' ? colors.primary : tone === 'filled' ? colors.cardHighlight : tone === 'success' ? withAlpha(colors.success, 0.15) : 'transparent',
        borderWidth: tone === 'outline' || tone === 'dashed' || tone === 'muted' ? 1.5 : 0,
        borderStyle: tone === 'dashed' ? 'dashed' : 'solid',
        borderColor: tone === 'outline' ? colors.textPrimary : tone === 'dashed' ? colors.textTertiary : colors.divider,
      }}
    >
      {icon ? <Icon icon={icon} size={small ? 13 : 15} color={fg} weight="bold" /> : null}
      <Text weight={600} style={{ fontSize: small ? 12 : 14, lineHeight: small ? 16 : 19, color: fg }}>
        {label}
      </Text>
    </View>
  );
}

const STATUS_LABEL_KEYS: Record<string, string> = {
  PENDING: 'pending',
  WAITING: 'waiting',
  CONFIRMED: 'confirmed',
  APPROVED: 'approved',
  CANCELLED: 'cancelled',
  REJECTED: 'rejected',
  COMPLETED: 'completed',
  IN_PROGRESS: 'inProgress',
  SUSPENDED: 'suspended',
  OPEN: 'statusOpen',
  RESOLVED: 'statusResolved',
  CLOSED: 'statusClosed',
  PENDING_APPROVAL: 'pendingApproval',
};

/** The fixed status vocabulary: shape and icon, never colour alone. */
const STATUS_STYLE: Record<string, { tone: BadgeTone; icon: AppIcon }> = {
  IN_PROGRESS: { tone: 'solid', icon: Wrench },
  CONFIRMED: { tone: 'outline', icon: Check },
  APPROVED: { tone: 'outline', icon: SealCheck },
  OPEN: { tone: 'outline', icon: CircleIcon },
  PENDING: { tone: 'dashed', icon: HourglassMedium },
  WAITING: { tone: 'dashed', icon: Clock },
  PENDING_APPROVAL: { tone: 'dashed', icon: HourglassMedium },
  NEEDS_CHANGES: { tone: 'dashed', icon: HourglassMedium },
  COMPLETED: { tone: 'success', icon: CheckCircle },
  CLOSED: { tone: 'success', icon: CheckCircle },
  RESOLVED: { tone: 'success', icon: CheckCircle },
  CANCELLED: { tone: 'muted', icon: X },
  REJECTED: { tone: 'muted', icon: Prohibit },
  SUSPENDED: { tone: 'muted', icon: PauseCircle },
};

export function useStatusLabel() {
  const { t } = useTranslation();
  return (status: string) => {
    const key = STATUS_LABEL_KEYS[status.toUpperCase()];
    return key ? t(key) : status;
  };
}

/** Backend status → chip. `label` overrides the default translation. */
export function StatusChip({ status, label, size }: { status: string; label?: string; size?: 'small' | 'default' }) {
  const text = useStatusLabel()(status);
  const style = STATUS_STYLE[status.toUpperCase()] ?? { tone: 'outline' as const, icon: undefined };
  return <Badge label={label ?? text} tone={style.tone} icon={style.icon} size={size} />;
}

/** Legacy name for StatusChip. */
export function StatusBadge({ status }: { status: string }) {
  return <StatusChip status={status} />;
}
