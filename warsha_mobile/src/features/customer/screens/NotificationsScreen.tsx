/**
 * Notifications: large title with "read all", then cards grouped by day
 * (today / yesterday / earlier). Each row has a tinted icon tile, the title
 * (bold while unread), the message, and the time with an unread dot. Logic
 * is the port of notification_screen.dart: tap marks one read, the header
 * action marks all. Booking and job notifications open their booking (or,
 * for an owner, the requests); outside Arabic their text is the app's own
 * translation, since the server writes it in Arabic.
 */
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useMutation } from '@tanstack/react-query';
import { postNotificationIdRead, postNotificationReadAll, useGetNotification, type NotificationDto } from '@warsha/api';
import { Divider, Card, IconTile, LargeTitleHeader, PressScale, QueryList, Text, toast, TopBar, type AppIcon } from '@/components/ui';
import { Alarm, Bell, CalendarCheck, CreditCard, Star } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { notificationEvent, notificationIcon, notificationTarget } from '../logic/bookings';
import { UserRole, useAuthStore } from '@/stores/auth';
import { formatShortDate, formatTime, timeAgo } from './shared';

const ICONS: Record<ReturnType<typeof notificationIcon>, AppIcon> = {
  'calendar-today': CalendarCheck,
  star: Star,
  alarm: Alarm,
  payment: CreditCard,
  notifications: Bell,
};

type Day = 'today' | 'yesterday' | 'earlier';
interface Group {
  day: Day;
  items: NotificationDto[];
}

function dayOf(iso: string | undefined, now = new Date()): Day {
  if (!iso) return 'earlier';
  const d = new Date(iso);
  const start = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  if (d.getTime() >= start) return 'today';
  if (d.getTime() >= start - 86_400_000) return 'yesterday';
  return 'earlier';
}

function groupByDay(list: NotificationDto[]): Group[] {
  const order: Day[] = ['today', 'yesterday', 'earlier'];
  return order.map((day) => ({ day, items: list.filter((n) => dayOf(n.createdAt) === day) })).filter((g) => g.items.length > 0);
}

/** "5 min ago" today, the clock time yesterday, the date before that. */
function whenLabel(iso: string | undefined, day: Day): string {
  if (!iso) return '';
  if (day === 'today') return timeAgo(iso);
  if (day === 'yesterday') {
    const d = new Date(iso);
    return formatTime(`${d.getHours()}:${String(d.getMinutes()).padStart(2, '0')}`);
  }
  return formatShortDate(iso);
}

export function NotificationsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const notifications = useGetNotification();
  const onError = (e: unknown) => toast.error(errorMessage(e, t));
  const readOne = useMutation({ mutationFn: (id: string) => postNotificationIdRead(id), onSuccess: () => void refresh('notifications'), onError });
  const readAll = useMutation({ mutationFn: () => postNotificationReadAll(), onSuccess: () => void refresh('notifications'), onError });
  const hasUnread = (notifications.data ?? []).some((n) => !n.isRead);
  const isOwner = useAuthStore((s) => s.user?.role) === UserRole.WorkshopOwner;
  const open = (n: NotificationDto) => {
    if (!n.isRead) readOne.mutate(n.id!);
    const target = notificationTarget(n, isOwner);
    if (target) router.push(target);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <TopBar />
      <LargeTitleHeader
        title={t('notifications')}
        actions={
          hasUnread ? (
            <PressScale haptic={false} onPress={() => readAll.mutate()} accessibilityRole="button" accessibilityLabel={t('markAllRead')} style={{ paddingVertical: 8 }}>
              <Text weight={600} style={{ fontSize: 16 }}>
                {t('readAll')}
              </Text>
            </PressScale>
          ) : undefined
        }
      />
      <QueryList
        query={notifications}
        data={groupByDay(notifications.data ?? [])}
        keyExtractor={(g) => g.day}
        contentPadding={20}
        bottomInset={insets.bottom + 20}
        itemGap={24}
        empty={{ icon: Bell, message: t('noNotifications') }}
        renderItem={({ item: g }) => (
          <View style={{ gap: 8 }}>
            <Text variant="subhead" weight={600} style={{ color: colors.textSecondary, paddingHorizontal: 4 }}>
              {t(g.day)}
            </Text>
            <Card padding={0} style={{ paddingHorizontal: 16 }}>
              {g.items.map((n, i) => (
                <View key={n.id}>
                  {i > 0 ? <Divider /> : null}
                  <NotificationRow notification={n} day={g.day} tappable={!!notificationTarget(n, isOwner)} onPress={() => open(n)} />
                </View>
              ))}
            </Card>
          </View>
        )}
      />
    </View>
  );
}

function NotificationRow({ notification: n, day, tappable, onPress }: { notification: NotificationDto; day: Day; tappable: boolean; onPress: () => void }) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const unread = !n.isRead;
  const event = notificationEvent(n);
  const translate = event && !i18n.language.startsWith('ar');
  const title = translate ? t(`notif_${event}_title`) : n.title;
  const message = translate ? t(`notif_${event}_body`) : n.message;
  return (
    <PressScale haptic={false} profile="card" disabled={!unread && !tappable} onPress={onPress} accessibilityLabel={title ?? undefined} accessibilityHint={message ?? undefined}>
      <View className="flex-row items-center" style={{ gap: 14, paddingVertical: 14 }}>
        <IconTile icon={ICONS[notificationIcon(n.type)]} color={unread ? colors.accent : undefined} />
        <View style={{ flex: 1 }}>
          <Text weight={unread ? 700 : 500} style={{ fontSize: 16, lineHeight: 22 }} numberOfLines={2}>
            {title}
          </Text>
          {message ? (
            <Text style={{ color: colors.textSecondary, fontSize: 14, lineHeight: 19, marginTop: 1 }} numberOfLines={2}>
              {message}
            </Text>
          ) : null}
        </View>
        <View style={{ alignItems: 'flex-end', gap: 6, alignSelf: 'flex-start', paddingTop: 2 }}>
          <Text style={{ color: colors.textTertiary, fontSize: 13 }} numberOfLines={1}>
            {whenLabel(n.createdAt, day)}
          </Text>
          {unread ? <View style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: colors.accent }} /> : null}
        </View>
      </View>
    </PressScale>
  );
}
