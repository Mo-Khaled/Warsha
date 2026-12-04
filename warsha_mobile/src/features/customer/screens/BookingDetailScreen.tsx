/** Port of booking_confirmation_screen.dart: booking details, cancel while pending. */
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { postBookingIdCancel, useGetBookingId } from '@warsha/api';
import { AppButton, Card, ErrorView, InfoRow, LoadingView, Screen, StatusBadge, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { canCancelBooking } from '../logic/bookings';
import { confirmCancelBooking, formatDate, formatTime } from './shared';

export function BookingDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const booking = useGetBookingId(id);
  const cancel = useMutation({
    mutationFn: () => postBookingIdCancel(id),
    onSuccess: () => {
      toast.success(t('bookingCancelled'));
      void refresh('bookings');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  if (booking.isPending) return <Screen title={t('bookingDetails')}><LoadingView /></Screen>;
  if (booking.isError) return <Screen title={t('bookingDetails')}><ErrorView error={booking.error} onRetry={() => void booking.refetch()} /></Screen>;
  const b = booking.data;

  return (
    <Screen title={t('bookingDetails')}>
      <ScrollView contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}>
        <Card>
          <View className="flex-row items-center justify-between">
            <Text variant="titleMedium" weight={700} style={{ flex: 1 }}>
              {b.workshopName ?? t('workshopFallbackTitle')}
            </Text>
            <StatusBadge status={b.status ?? ''} />
          </View>
          <InfoRow icon="build" label={t('service')} value={b.serviceName ?? undefined} />
          <InfoRow icon="directions-car" label={t('vehicle')} value={b.vehicleInfo ?? undefined} />
          <InfoRow icon="calendar-today" label={t('date')} value={formatDate(b.bookingDate)} />
          <InfoRow icon="access-time" label={t('time')} value={formatTime(b.bookingTime)} />
          <InfoRow icon="notes" label={t('notesLabel')} value={b.notes ?? undefined} />
        </Card>
        {b.workshopId ? (
          <AppButton outlined text={t('goToWorkshop')} onPress={() => router.push({ pathname: '/customer/workshops/[id]', params: { id: b.workshopId! } })} />
        ) : null}
        {canCancelBooking(b) ? (
          <AppButton
            outlined
            text={t('cancel')}
            foregroundColor={colors.error}
            loading={cancel.isPending}
            onPress={() => confirmCancelBooking(t, () => cancel.mutate())}
          />
        ) : null}
        <AppButton text={t('backToHome')} onPress={() => router.dismissTo('/customer')} />
      </ScrollView>
    </Screen>
  );
}
