/**
 * Customer home. Port of customer_dashboard_screen.dart and
 * dashboard_extra_sections.dart: greeting, primary vehicle, upcoming booking,
 * featured workshop, promotions and Warsha news.
 */
import { RefreshControl, ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import {
  postBookingIdCancel,
  useGetAnnouncement,
  useGetBookingMy,
  useGetVehicle,
  useGetWorkshopSearch,
  type BookingDto,
} from '@warsha/api';
import {
  AppButton,
  Card,
  NotificationBell,
  PressScale,
  RatingStars,
  Screen,
  SectionHeader,
  SkeletonBox,
  StatusBadge,
  Text,
  toast,
  WorkshopAvatar,
} from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { displayName, localizeDigits } from '@/lib/locale';
import { prefs, PrefKey } from '@/lib/storage';
import { refresh } from '@/lib/refresh';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { useCustomerDashboard } from '../api';
import { canCancelBooking, upcomingBooking } from '../logic/bookings';
import { formatPlateNumber, vehicleTitleWithYear } from '../logic/vehicles';
import { pickFeaturedWorkshop } from '../logic/workshops';
import { confirmCancelBooking, formatBookingWhen } from './shared';

function greetingKey(hour = new Date().getHours()) {
  if (hour < 12) return 'greetingMorning';
  if (hour < 18) return 'greetingAfternoon';
  return 'greetingEvening';
}

export function HomeScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const user = useAuthStore((s) => s.user);
  const dashboard = useCustomerDashboard();
  const vehicles = useGetVehicle();
  const bookings = useGetBookingMy();
  const workshops = useGetWorkshopSearch();
  const promotions = useGetAnnouncement({ type: 'PROMOTION' });
  const news = useGetAnnouncement({ type: 'NEWS' });

  const primaryId = prefs.get(PrefKey.primaryVehicleId);
  const vehicleList = vehicles.data ?? [];
  const primary = vehicleList.find((v) => v.id === primaryId) ?? vehicleList[0];
  const upcoming = upcomingBooking(bookings.data ?? []);
  const featured = pickFeaturedWorkshop(workshops.data ?? []);

  const refetchAll = () =>
    Promise.all([dashboard.refetch(), vehicles.refetch(), bookings.refetch(), workshops.refetch(), promotions.refetch(), news.refetch()]);

  return (
    <Screen
      showBack={false}
      title={`${t(greetingKey())}، ${displayName(user?.fullName, user?.nameAr).split(' ')[0] ?? ''}`}
      actions={
        <>
          <NotificationBell unreadCount={dashboard.data?.unreadNotifications ?? 0} onPress={() => router.push('/customer/notifications')} />
          <PressScale onPress={() => router.push('/customer/settings')} accessibilityLabel={t('settings')} style={{ padding: 10 }}>
            <MaterialIcons name="settings" size={22} color={colors.textPrimary} />
          </PressScale>
        </>
      }
    >
      <ScrollView
        contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 32 }}
        refreshControl={<RefreshControl refreshing={false} onRefresh={() => void refetchAll()} tintColor={colors.primary} />}
      >
        <SectionHeader label={t('yourFleetLabel')} />
        {vehicles.isPending ? (
          <SkeletonBox height={120} radius={16} />
        ) : primary ? (
          <Card onPress={() => router.push({ pathname: '/customer/vehicles/[id]', params: { id: primary.id! } })}>
            <Text variant="titleMedium" weight={700}>
              {vehicleTitleWithYear(primary)}
            </Text>
            {primary.plateNumber ? <Text style={{ color: colors.textMuted, marginTop: 4 }}>{formatPlateNumber(primary.plateNumber)}</Text> : null}
            {vehicleList.length > 1 ? (
              <Text style={{ color: colors.primary, marginTop: 8 }} onPress={() => router.push('/customer/vehicles')}>
                {t('viewAll')} ({localizeDigits(vehicleList.length)})
              </Text>
            ) : null}
          </Card>
        ) : (
          <Card onPress={() => router.push('/customer/vehicles/add')}>
            <Text variant="titleMedium" weight={700}>
              {t('addFirstVehicleTitle')}
            </Text>
            <Text style={{ color: colors.textMuted, marginTop: 4 }}>{t('addFirstVehicleSubtitle')}</Text>
          </Card>
        )}

        <SectionHeader label={t('upcomingLabel')} />
        {bookings.isPending ? (
          <SkeletonBox height={96} radius={16} />
        ) : upcoming ? (
          <UpcomingBookingCard booking={upcoming} />
        ) : (
          <Card onPress={() => router.push('/customer/workshops')}>
            <Text weight={700}>{t('noUpcomingBookingsTitle')}</Text>
            <Text style={{ color: colors.textMuted, marginTop: 4 }}>{t('findWorkshopToGetStarted')}</Text>
          </Card>
        )}

        {featured ? (
          <>
            <SectionHeader label={t('featuredWorkshopLabel')} />
            <Card onPress={() => router.push({ pathname: '/customer/workshops/[id]', params: { id: featured.id! } })}>
              <View className="flex-row items-center" style={{ gap: 12 }}>
                <WorkshopAvatar name={featured.name ?? ''} photos={featured.photos} size={48} />
                <View style={{ flex: 1 }}>
                  <Text weight={700}>{featured.name}</Text>
                  <View className="flex-row items-center" style={{ gap: 6, marginTop: 4 }}>
                    <RatingStars rating={featured.ratingAverage ?? 0} size={14} />
                    <Text style={{ color: colors.textMuted, fontSize: 12 }}>
                      {t('reviewsCount', { count: featured.reviewCount ?? 0 })}
                    </Text>
                  </View>
                </View>
                <Text style={{ color: featured.isOpen ? colors.success : colors.error, fontSize: 12 }}>{featured.isOpen ? t('open') : t('closed')}</Text>
              </View>
            </Card>
          </>
        ) : null}

        {(promotions.data ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('dashboardPromotionsLabel')} />
            {promotions.data!.map((p) => (
              <Card
                key={p.id}
                onPress={p.workshopId ? () => router.push({ pathname: '/customer/workshops/[id]', params: { id: p.workshopId! } }) : undefined}
              >
                <Text style={{ color: colors.primary, fontSize: 12 }}>{p.workshopName ?? t('offerLabel')}</Text>
                <Text weight={700} style={{ marginTop: 2 }}>
                  {p.title}
                </Text>
                {p.body ? <Text style={{ color: colors.textMuted, marginTop: 4 }}>{p.body}</Text> : null}
              </Card>
            ))}
          </>
        ) : null}

        {(news.data ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('warshaNewsLabel')} />
            {news.data!.map((n) => (
              <Card key={n.id}>
                <Text weight={700}>{n.title}</Text>
                {n.body ? <Text style={{ color: colors.textMuted, marginTop: 4 }}>{n.body}</Text> : null}
              </Card>
            ))}
          </>
        ) : null}
      </ScrollView>
    </Screen>
  );
}

function UpcomingBookingCard({ booking }: { booking: BookingDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const cancel = useMutation({
    mutationFn: () => postBookingIdCancel(booking.id!),
    onSuccess: () => {
      toast.success(t('bookingCancelled'));
      void refresh('bookings');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });
  return (
    <Card onPress={() => router.push({ pathname: '/customer/bookings/[id]', params: { id: booking.id! } })}>
      <View className="flex-row items-center justify-between">
        <Text weight={700} style={{ flex: 1 }}>
          {booking.workshopName ?? t('workshopFallbackTitle')}
        </Text>
        <StatusBadge status={booking.status ?? ''} />
      </View>
      <Text style={{ color: colors.textMuted, marginTop: 4 }}>{booking.serviceName ?? t('workshopServiceFallback')}</Text>
      <Text style={{ color: colors.textSecondary, marginTop: 4 }}>{formatBookingWhen(booking, t)}</Text>
      {canCancelBooking(booking) ? (
        <View style={{ marginTop: 12 }}>
          <AppButton outlined text={t('cancel')} loading={cancel.isPending} onPress={() => confirmCancelBooking(t, () => cancel.mutate())} />
        </View>
      ) : null}
    </Card>
  );
}
