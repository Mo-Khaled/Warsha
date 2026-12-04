/** Port of my_bookings_screen.dart: status filter, list, cancel pending. */
import { useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { postBookingIdCancel, useGetBookingMy, type BookingDto } from '@warsha/api';
import { AppButton, Card, Chip, QueryList, Screen, StatusBadge, Text, toast, useStatusLabel } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { BOOKING_STATUS_FILTERS, canCancelBooking, filterBookings } from '../logic/bookings';
import { confirmCancelBooking, formatBookingWhen } from './shared';

export function MyBookingsScreen() {
  const { t } = useTranslation();
  const statusLabel = useStatusLabel();
  const bookings = useGetBookingMy();
  const [status, setStatus] = useState<string | null>(null);
  const cancel = useMutation({
    mutationFn: (id: string) => postBookingIdCancel(id),
    onSuccess: () => {
      toast.success(t('bookingCancelled'));
      void refresh('bookings');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  return (
    <Screen showBack={false} title={t('myBookings')}>
      <QueryList
        query={bookings}
        data={filterBookings(bookings.data ?? [], status)}
        keyExtractor={(b) => b.id!}
        empty={{ icon: 'event-busy', message: t('noBookings'), actionLabel: t('findAWorkshop'), onAction: () => router.push('/customer/workshops') }}
        header={
          <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 8, paddingBottom: 12 }}>
            {BOOKING_STATUS_FILTERS.map((s) => (
              <Chip key={s ?? 'all'} label={s ? statusLabel(s) : t('all')} selected={status === s} onPress={() => setStatus(s)} />
            ))}
          </ScrollView>
        }
        renderItem={({ item }) => (
          <BookingCard
            booking={item}
            cancelling={cancel.isPending && cancel.variables === item.id}
            onCancel={canCancelBooking(item) ? () => confirmCancelBooking(t, () => cancel.mutate(item.id!)) : undefined}
          />
        )}
      />
    </Screen>
  );
}

function BookingCard({ booking: b, onCancel, cancelling }: { booking: BookingDto; onCancel?: () => void; cancelling: boolean }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Card onPress={() => router.push({ pathname: '/customer/bookings/[id]', params: { id: b.id! } })}>
      <View className="flex-row items-center justify-between" style={{ gap: 8 }}>
        <Text weight={700} style={{ flex: 1 }}>
          {b.workshopName ?? t('workshopFallbackTitle')}
        </Text>
        <StatusBadge status={b.status ?? ''} />
      </View>
      <Text style={{ color: colors.textSecondary, marginTop: 4 }}>{b.serviceName ?? t('workshopServiceFallback')}</Text>
      {b.vehicleInfo ? <Text style={{ color: colors.textMuted, marginTop: 2 }}>{b.vehicleInfo}</Text> : null}
      <Text style={{ color: colors.textMuted, marginTop: 2 }}>{formatBookingWhen(b, t)}</Text>
      {onCancel ? (
        <View style={{ marginTop: 12 }}>
          <AppButton outlined text={t('cancel')} foregroundColor={colors.error} loading={cancelling} onPress={onCancel} />
        </View>
      ) : null}
    </Card>
  );
}
