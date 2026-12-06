/**
 * Layout surfaces from the identity: grouped rounded cards (radius 22, no
 * shadow: separation comes from card on background), list rows with an icon
 * tile, section headers, the large title header, the top bar with round
 * 44px buttons, and the bottom action bar.
 */
import { Children, Fragment, isValidElement, type ReactNode } from 'react';
import { View, type StyleProp, type ViewStyle } from 'react-native';
import { router } from 'expo-router';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTranslation } from 'react-i18next';
import { useTheme } from '@/theme/ThemeProvider';
import { raised } from '@/theme/elevation';
import { withAlpha } from '@/theme/color';
import { Glass, floatShadow } from './Glass';
import { Icon, type AppIcon } from './Icon';
import { ArrowLeft, Bell, CaretRight } from './icons';
import { PressScale } from './PressScale';
import { Text } from './Text';

// ── Cards ────────────────────────────────────────────────────────────────

export interface CardProps {
  children: ReactNode;
  onPress?: () => void;
  padding?: number;
  /** Inverted card: primary fill (black in light, white in dark). */
  inverted?: boolean;
  /** 1.5px text-primary border, for the selected or most urgent card. */
  outlined?: boolean;
  accessibilityLabel?: string;
  style?: StyleProp<ViewStyle>;
}

export function Card({ children, onPress, padding = 16, inverted, outlined, accessibilityLabel, style }: CardProps) {
  const { colors, scheme } = useTheme();
  const body = (
    <View
      style={[
        { backgroundColor: inverted ? colors.primary : colors.card, borderRadius: 22, padding },
        raised(scheme),
        outlined ? { borderWidth: 1.5, borderColor: colors.textPrimary } : null,
        style,
      ]}
    >
      {children}
    </View>
  );
  return onPress ? (
    <PressScale profile="card" onPress={onPress} accessibilityLabel={accessibilityLabel}>
      {body}
    </PressScale>
  ) : (
    body
  );
}

/** Legacy name: the glass look is gone, it is a plain card now. */
export function GlassCard({ children, padding, onPress, accessibilityLabel, style }: { children: ReactNode; padding?: number; onPress?: () => void; accessibilityLabel?: string; style?: StyleProp<ViewStyle>; radius?: number; borderColor?: string; opacity?: number; blur?: boolean }) {
  return (
    <Card padding={padding} onPress={onPress} accessibilityLabel={accessibilityLabel} style={style}>
      {children}
    </Card>
  );
}

export function Divider({ inset = 0 }: { inset?: number }) {
  const { colors } = useTheme();
  return <View style={{ height: 1, backgroundColor: colors.divider, marginStart: inset }} />;
}

/** A card of rows separated by hairlines (settings, lists, history). */
export function ListGroup({ children, style }: { children: ReactNode; style?: StyleProp<ViewStyle> }) {
  const items = Children.toArray(children).filter(isValidElement);
  return (
    <Card padding={0} style={[{ paddingHorizontal: 16 }, style]}>
      {items.map((child, i) => (
        <Fragment key={child.key ?? i}>
          {i > 0 ? <Divider /> : null}
          {child}
        </Fragment>
      ))}
    </Card>
  );
}

// ── Rows ─────────────────────────────────────────────────────────────────

/** Square tile behind a row or card icon; a coloured icon gets a tint of its colour behind it. */
export function IconTile({ icon, size = 40, color, background }: { icon: AppIcon; size?: number; color?: string; background?: string }) {
  const { colors } = useTheme();
  const tint = color && color !== colors.textPrimary && color !== colors.textSecondary ? withAlpha(color, 0.15) : colors.cardHighlight;
  return (
    <View style={{ width: size, height: size, borderRadius: size * 0.3, backgroundColor: background ?? tint, alignItems: 'center', justifyContent: 'center' }}>
      <Icon icon={icon} size={size * 0.5} color={color ?? colors.textPrimary} weight="fill" />
    </View>
  );
}

export interface ListRowProps {
  icon?: AppIcon;
  /** Icon colour, e.g. a service category colour. */
  iconColor?: string;
  title: string;
  subtitle?: string;
  /** Short value before the chevron ("العربية", "تلقائي"). */
  value?: string;
  onPress?: () => void;
  danger?: boolean;
  /** Replaces the value and chevron. */
  right?: ReactNode;
}

export function ListRow({ icon, iconColor, title, subtitle, value, onPress, danger, right }: ListRowProps) {
  const { colors } = useTheme();
  const color = danger ? colors.error : colors.textPrimary;
  return (
    <PressScale onPress={onPress} disabled={!onPress} profile="card" haptic={false} accessibilityLabel={value ? `${title}, ${value}` : title} accessibilityHint={subtitle}>
      <View className="flex-row items-center" style={{ gap: 14, minHeight: 64, paddingVertical: 12 }}>
        {icon ? <IconTile icon={icon} color={danger ? colors.error : iconColor} /> : null}
        <View style={{ flex: 1 }}>
          <Text weight={500} style={{ fontSize: 17, lineHeight: 23, color }}>
            {title}
          </Text>
          {subtitle ? (
            <Text style={{ color: colors.textSecondary, fontSize: 14, lineHeight: 19, marginTop: 1 }}>{subtitle}</Text>
          ) : null}
        </View>
        {right ?? (
          <View className="flex-row items-center" style={{ gap: 6 }}>
            {value ? <Text style={{ color: colors.textTertiary, fontSize: 16 }}>{value}</Text> : null}
            {onPress ? <Icon icon={CaretRight} size={18} color={colors.textTertiary} directional /> : null}
          </View>
        )}
      </View>
    </PressScale>
  );
}

/** Label/value line for detail screens and receipts. */
export function InfoRow({ icon, label, value }: { icon?: AppIcon; label: string; value?: ReactNode }) {
  const { colors } = useTheme();
  if (value == null || value === '') return null;
  return (
    <View className="flex-row items-center" style={{ gap: 10, minHeight: 48, paddingVertical: 10 }}>
      {icon ? <Icon icon={icon} size={18} color={colors.textTertiary} /> : null}
      <Text style={{ color: colors.textSecondary, fontSize: 16 }}>{label}</Text>
      <View style={{ flex: 1, alignItems: 'flex-end' }}>
        {typeof value === 'string' ? (
          <Text weight={600} style={{ fontSize: 16, textAlign: 'right' }}>
            {value}
          </Text>
        ) : (
          value
        )}
      </View>
    </View>
  );
}

// ── Headers ──────────────────────────────────────────────────────────────

/**
 * Sentence-case section label. "small" sits above grouped cards (grey);
 * "large" is a bold title above content ("سجل الصيانة"). Optional text action.
 */
export function SectionHeader({ label, size = 'small', action }: { label: string; size?: 'small' | 'large'; action?: { label: string; onPress: () => void } }) {
  const { colors } = useTheme();
  const large = size === 'large';
  return (
    <View className="flex-row items-center" style={{ paddingHorizontal: large ? 0 : 4, marginTop: large ? 8 : 12, marginBottom: large ? 2 : 0 }}>
      <Text accessibilityRole="header" variant={large ? 'title2' : 'subhead'} weight={large ? 700 : 600} style={{ flex: 1, color: large ? colors.textPrimary : colors.textSecondary }}>
        {label}
      </Text>
      {action ? (
        <PressScale onPress={action.onPress} haptic={false} accessibilityLabel={action.label} style={{ minHeight: 44, justifyContent: 'center' }}>
          <Text weight={500} style={{ fontSize: 16 }}>
            {action.label}
          </Text>
        </PressScale>
      ) : null}
    </View>
  );
}

/** Round 44px glass button for top bars and headers. */
export function RoundButton({ icon, onPress, accessibilityLabel, directional, dot, size = 44 }: { icon: AppIcon; onPress: () => void; accessibilityLabel: string; directional?: boolean; dot?: boolean; size?: number }) {
  const { colors } = useTheme();
  return (
    <PressScale onPress={onPress} accessibilityLabel={accessibilityLabel} haptic={false} style={{ width: size, height: size }}>
      <Glass radius={size / 2} interactive material="thin" variant="clear" style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
        <Icon icon={icon} size={22} color={colors.textPrimary} directional={directional} />
      </Glass>
      {dot ? <View style={{ position: 'absolute', top: 9, end: 10, width: 10, height: 10, borderRadius: 5, backgroundColor: colors.error }} /> : null}
    </PressScale>
  );
}

export function NotificationBell({ unreadCount, onPress }: { unreadCount: number; onPress: () => void }) {
  const { t } = useTranslation();
  return <RoundButton icon={Bell} onPress={onPress} accessibilityLabel={t('notifications')} dot={unreadCount > 0} />;
}

export function BackButton({ onPress }: { onPress?: () => void }) {
  const { t } = useTranslation();
  return (
    <RoundButton
      icon={ArrowLeft}
      directional
      accessibilityLabel={t('back')}
      onPress={onPress ?? (() => (router.canGoBack() ? router.back() : undefined))}
    />
  );
}

/** Tab-root header: large bold title at the start, round actions at the end. */
export function LargeTitleHeader({ title, eyebrow, actions }: { title: string; eyebrow?: string; actions?: ReactNode }) {
  const { colors } = useTheme();
  return (
    <View style={{ paddingHorizontal: 20, paddingTop: 8, paddingBottom: 12 }}>
      {eyebrow ? <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{eyebrow}</Text> : null}
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <Text accessibilityRole="header" variant="largeTitle" numberOfLines={2} style={{ flex: 1 }}>
          {title}
        </Text>
        {actions ? <View className="flex-row items-center" style={{ gap: 8 }}>{actions}</View> : null}
      </View>
    </View>
  );
}

/** Pushed-screen bar: round back button, centred title, round actions. */
export function TopBar({ title, showBack = true, onBack, actions }: { title?: string; showBack?: boolean; onBack?: () => void; actions?: ReactNode }) {
  return (
    <View className="flex-row items-center" style={{ paddingHorizontal: 12, paddingVertical: 6, minHeight: 56 }}>
      <View style={{ minWidth: 44, alignItems: 'flex-start' }}>{showBack ? <BackButton onPress={onBack} /> : null}</View>
      <View style={{ flex: 1, alignItems: 'center', paddingHorizontal: 8 }}>
        {title ? (
          <Text accessibilityRole="header" variant="headline" weight={600} numberOfLines={1}>
            {title}
          </Text>
        ) : null}
      </View>
      <View className="flex-row items-center" style={{ minWidth: 44, justifyContent: 'flex-end', gap: 8 }}>
        {actions}
      </View>
    </View>
  );
}

/**
 * Floating glass panel at the bottom of a pushed screen (content scrolls under it when
 * it is a Screen `footer`): optional summary line ("الإجمالي التقديري
 * ١٬٣٠٠ ج.م"), then the buttons.
 */
export function BottomActionBar({ children, summary }: { children: ReactNode; summary?: { label: string; value: string } }) {
  const { colors, scheme } = useTheme();
  const insets = useSafeAreaInsets();
  return (
    <View style={[{ marginHorizontal: 12, marginBottom: Math.max(insets.bottom - 6, 12), borderRadius: 32 }, floatShadow(scheme)]}>
    <Glass radius={32} variant="clear" tint={0.45} style={{ padding: 10, paddingTop: summary ? 14 : 10, gap: 12 }}>
      {summary ? (
        <View className="flex-row items-center" style={{ gap: 12, paddingHorizontal: 10 }}>
          <Text style={{ flex: 1, color: colors.textSecondary, fontSize: 16 }}>{summary.label}</Text>
          <Text variant="title2">{summary.value}</Text>
        </View>
      ) : null}
      <View className="flex-row" style={{ gap: 10 }}>
        {Children.map(children, (c) => (c ? <View style={{ flex: 1 }}>{c}</View> : null))}
      </View>
    </Glass>
    </View>
  );
}
