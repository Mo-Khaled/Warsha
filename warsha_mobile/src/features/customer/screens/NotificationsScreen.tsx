/** Port of notification_screen.dart: list, mark one / all as read. */
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { postNotificationIdRead, postNotificationReadAll, useGetNotification } from '@warsha/api';
import { Card, PressScale, QueryList, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { notificationIcon } from '../logic/bookings';
import { timeAgo } from './shared';

export function NotificationsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const notifications = useGetNotification();
  const onError = (e: unknown) => toast.error(errorMessage(e, t));
  const readOne = useMutation({ mutationFn: (id: string) => postNotificationIdRead(id), onSuccess: () => void refresh('notifications'), onError });
  const readAll = useMutation({ mutationFn: () => postNotificationReadAll(), onSuccess: () => void refresh('notifications'), onError });
  const hasUnread = (notifications.data ?? []).some((n) => !n.isRead);

  return (
    <Screen
      title={t('notifications')}
      actions={
        hasUnread ? (
          <PressScale onPress={() => readAll.mutate()} accessibilityLabel={t('markAllRead')} style={{ padding: 10 }}>
            <MaterialIcons name="done-all" size={22} color={colors.textPrimary} />
          </PressScale>
        ) : undefined
      }
    >
      <QueryList
        query={notifications}
        data={notifications.data}
        keyExtractor={(n) => n.id!}
        empty={{ icon: 'notifications-none', message: t('noNotifications') }}
        renderItem={({ item: n }) => (
          <Card onPress={n.isRead ? undefined : () => readOne.mutate(n.id!)} style={n.isRead ? undefined : { borderColor: colors.primary }}>
            <View className="flex-row" style={{ gap: 12 }}>
              <MaterialIcons name={notificationIcon(n.type)} size={22} color={colors.primary} />
              <View style={{ flex: 1 }}>
                <Text weight={n.isRead ? 400 : 700}>{n.title}</Text>
                {n.message ? <Text style={{ color: colors.textSecondary, marginTop: 2 }}>{n.message}</Text> : null}
                <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 4 }}>{timeAgo(n.createdAt)}</Text>
              </View>
            </View>
          </Card>
        )}
      />
    </Screen>
  );
}
