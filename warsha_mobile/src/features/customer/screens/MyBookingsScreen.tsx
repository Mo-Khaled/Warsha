/**
 * My bookings: large title, status filter pills, and one card per booking
 * (status chip and when, workshop, service and vehicle, cancel while
 * pending). Logic is the port of my_bookings_screen.dart.
 */
import { useState } from 'react';
import { View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useMutation } from '@tanstack/react-query';
import { postBookingIdCancel, useGetBookingMy, type BookingDto } from '@warsha/api';
import { AppButton, Card, FilterPill, FilterRow, LargeTitleHeader, QueryList, StatusChip, TAB_BAR_SPACE, Text, toast, useStatusLabel } from '@/components/ui';
import { CalendarBlank } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { BOOKING_STATUS_FILTERS, canCancelBooking, filterBookings } from '../logic/bookings';
import { confirmCancelBooking, formatBookingWhen } from './shared';

export function MyBookingsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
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
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <LargeTitleHeader title={t('myBookings')} />
      <QueryList
        query={bookings}
        data={filterBookings(bookings.data ?? [], status)}
        keyExtractor={(b) => b.id!}
        contentPadding={20}
        bottomInset={TAB_BAR_SPACE + insets.bottom}
        empty={{ icon: CalendarBlank, message: t('noBookings'), actionLabel: t('findAWorkshop'), onAction: () => router.push('/customer/workshops') }}
        header={
          <View style={{ paddingBottom: 14 }}>
            <FilterRow>
              {BOOKING_STATUS_FILTERS.map((s) => (
                <FilterPill key={s ?? 'all'} label={s ? statusLabel(s) : t('all')} selected={status === s} onPress={() => setStatus(s)} />
              ))}
            </FilterRow>
          </View>
        }
        renderItem={({ item }) => (
          <BookingCard
            booking={item}
            cancelling={cancel.isPending && cancel.variables === item.id}
            onCancel={canCancelBooking(item) ? () => confirmCancelBooking(t, () => cancel.mutate(item.id!)) : undefined}
          />
        )}
      />
    </View>
  );
}

function BookingCard({ booking: b, onCancel, cancelling }: { booking: BookingDto; onCancel?: () => void; cancelling: boolean }) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const status = (b.status ?? '').toUpperCase();
  const inactive = status === 'CANCELLED' || status === 'REJECTED';
  const details = [b.serviceName ? localizeServiceName(b.serviceName) : t('workshopServiceFallback'), b.vehicleInfo].filter(Boolean);
  return (
    <Card onPress={() => router.push({ pathname: '/customer/bookings/[id]', params: { id: b.id! } })}>
      <View className="flex-row items-center" style={{ gap: 10 }}>
        {status ? <StatusChip status={status} size="small" /> : null}
        <Text style={{ flex: 1, textAlign: 'right', color: colors.textSecondary, fontSize: 14 }} numberOfLines={1}>
          {formatBookingWhen(b, t)}
        </Text>
      </View>
      <View className="flex-row items-end" style={{ gap: 12, marginTop: 12 }}>
        <View style={{ flex: 1 }}>
          <Text variant="headline" numberOfLines={1} style={{ color: inactive ? colors.textSecondary : colors.textPrimary }}>
            {b.workshopName ?? t('workshopFallbackTitle')}
          </Text>
          <Text style={{ color: colors.textSecondary, fontSize: 14, marginTop: 2 }} numberOfLines={1}>
            {/* Each item in its own isolate so Latin API names keep the list in Arabic (RTL) order. */}
            {i18n.language === 'ar' ? `\u200F${details.map((d) => `\u2068${d}\u2069`).join('، ')}` : details.join(', ')}
          </Text>
        </View>
        {onCancel ? <AppButton variant="destructive" size="small" text={t('cancel')} loading={cancelling} onPress={onCancel} /> : null}
      </View>
    </Card>
  );
}
