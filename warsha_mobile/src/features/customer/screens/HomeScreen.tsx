/**
 * Customer home, in the style of a health summary: large title, raised cards
 * that each answer one question (my car, my next appointment), a big number
 * with a small unit, then the two main actions. Featured workshop, offers and
 * Warsha news follow. Data and actions are unchanged from the port of
 * customer_dashboard_screen.dart and dashboard_extra_sections.dart.
 */
import { useCallback, useState, type ReactNode } from 'react';
import { RefreshControl, ScrollView, View } from 'react-native';
import { router, useFocusEffect } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useMutation } from '@tanstack/react-query';
import {
  postBookingIdCancel,
  useGetAnnouncement,
  useGetBookingMy,
  useGetVehicle,
  useGetWorkshopSearch,
  type BookingDto,
  type VehicleDto,
} from '@warsha/api';
import {
  AppButton,
  Card,
  Icon,
  IconTile,
  LargeTitleHeader,
  NotificationBell,
  PlateBadge,
  PressScale,
  RatingStars,
  SectionHeader,
  SkeletonBox,
  StatusChip,
  TAB_BAR_SPACE,
  Text,
  toast,
  UserAvatar,
  WorkshopAvatar,
  type AppIcon,
} from '@/components/ui';
import { CalendarCheck, Car, CaretRight, Megaphone, Plus, Tag } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { displayName, localizeDigits } from '@/lib/locale';
import { prefs, PrefKey } from '@/lib/storage';
import { refresh } from '@/lib/refresh';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { categoryColors } from '@/theme/tokens';
import { useCustomerDashboard } from '../api';
import { canCancelBooking, upcomingBooking } from '../logic/bookings';
import { PLATE_BAND_COLOR, splitPlateNumber, vehicleTitleWithYear } from '../logic/vehicles';
import { pickFeaturedWorkshop } from '../logic/workshops';
import { confirmCancelBooking, formatBookingWhen } from './shared';

/** Comma for joining phrases in the current language. */
const listComma = (lang: string) => (lang === 'ar' ? '، ' : ', ');

function greetingKey(hour = new Date().getHours()) {
  if (hour < 12) return 'greetingMorning';
  if (hour < 18) return 'greetingAfternoon';
  return 'greetingEvening';
}

export function HomeScreen() {
  const { t, i18n } = useTranslation();
  const { colors, scheme } = useTheme();
  const insets = useSafeAreaInsets();
  const user = useAuthStore((s) => s.user);
  const dashboard = useCustomerDashboard();
  const vehicles = useGetVehicle();
  const bookings = useGetBookingMy();
  const workshops = useGetWorkshopSearch();
  const promotions = useGetAnnouncement({ type: 'PROMOTION' });
  const news = useGetAnnouncement({ type: 'NEWS' });
  const palette = categoryColors[scheme];

  // Re-read on focus: the main car is changed on the My cars tab.
  const [primaryId, setPrimaryId] = useState(() => prefs.get(PrefKey.primaryVehicleId));
  useFocusEffect(useCallback(() => setPrimaryId(prefs.get(PrefKey.primaryVehicleId)), []));
  const [refreshing, setRefreshing] = useState(false);
  const vehicleList = vehicles.data ?? [];
  const primary = vehicleList.find((v) => v.id === primaryId) ?? vehicleList[0];
  const upcoming = upcomingBooking(bookings.data ?? []);
  const featured = pickFeaturedWorkshop(workshops.data ?? []);
  const name = displayName(user?.fullName, user?.nameAr);
  // Some greeting strings already end with a comma.
  const hello = t(greetingKey());
  const greeting = `${hello}${/[,،]$/.test(hello) ? ' ' : listComma(i18n.language)}${name.split(' ')[0] ?? ''}`;

  const refetchAll = async () => {
    setRefreshing(true);
    try {
      await Promise.all([dashboard.refetch(), vehicles.refetch(), bookings.refetch(), workshops.refetch(), promotions.refetch(), news.refetch()]);
    } finally {
      setRefreshing(false);
    }
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <ScrollView
        contentContainerStyle={{ paddingBottom: TAB_BAR_SPACE + insets.bottom }}
        refreshControl={<RefreshControl refreshing={refreshing} onRefresh={() => void refetchAll()} tintColor={colors.textPrimary} />}
      >
        <LargeTitleHeader
          eyebrow={greeting}
          title={t('home')}
          actions={
            <View className="flex-row items-center" style={{ gap: 10 }}>
              <NotificationBell unreadCount={dashboard.data?.unreadNotifications ?? 0} onPress={() => router.push('/customer/notifications')} />
              <PressScale haptic={false} accessibilityRole="button" accessibilityLabel={t('settings')} onPress={() => router.push('/customer/settings')}>
                <UserAvatar name={name} photoUrl={user?.photoUrl} size={44} />
              </PressScale>
            </View>
          }
        />

        <View style={{ paddingHorizontal: 20, gap: 12 }}>
          {vehicles.isPending ? (
            <SkeletonBox height={150} radius={22} />
          ) : primary ? (
            <VehicleCard vehicle={primary} count={vehicleList.length} />
          ) : (
            <Card onPress={() => router.push('/customer/vehicles/add')}>
              <CardHeading icon={Car} title={t('addFirstVehicleTitle')} chevron />
              <Text style={{ color: colors.textSecondary, marginTop: 6, fontSize: 15 }}>{t('addFirstVehicleSubtitle')}</Text>
            </Card>
          )}

          {bookings.isPending ? (
            <SkeletonBox height={120} radius={22} />
          ) : upcoming ? (
            <UpcomingBookingCard booking={upcoming} />
          ) : (
            <Card onPress={() => router.push('/customer/workshops')}>
              <CardHeading icon={CalendarCheck} title={t('noUpcomingBookingsTitle')} chevron />
              <Text style={{ color: colors.textSecondary, marginTop: 6, fontSize: 15 }}>{t('findWorkshopToGetStarted')}</Text>
            </Card>
          )}

          <View className="flex-row" style={{ gap: 12, marginTop: 4 }}>
            <View style={{ flex: 1 }}>
              <AppButton icon={Plus} text={t('bookNow')} onPress={() => router.push('/customer/workshops')} />
            </View>
            <View style={{ flex: 1 }}>
              <AppButton variant="neutral" icon={Car} text={t('myVehicles')} onPress={() => router.push('/customer/vehicles')} />
            </View>
          </View>

          {featured ? (
            <>
              <SectionHeader label={t('featuredWorkshopLabel')} />
              <Card onPress={() => router.push({ pathname: '/customer/workshops/[id]', params: { id: featured.id! } })}>
                <View className="flex-row items-center" style={{ gap: 12 }}>
                  <WorkshopAvatar name={featured.name ?? ''} photos={featured.photos} size={52} />
                  <View style={{ flex: 1 }}>
                    <Text weight={600} style={{ fontSize: 17 }}>
                      {featured.name}
                    </Text>
                    <View className="flex-row items-center" style={{ gap: 6, marginTop: 4 }}>
                      <RatingStars rating={featured.ratingAverage ?? 0} size={14} />
                      <Text style={{ color: colors.textSecondary, fontSize: 13 }}>{localizeDigits(t('reviewsCount', { count: featured.reviewCount ?? 0 }))}</Text>
                    </View>
                  </View>
                  <View className="flex-row items-center" style={{ gap: 6 }}>
                    <View style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: featured.isOpen ? colors.success : colors.textTertiary }} />
                    <Text weight={600} style={{ fontSize: 14, color: featured.isOpen ? colors.success : colors.textSecondary }}>
                      {featured.isOpen ? t('open') : t('closed')}
                    </Text>
                  </View>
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
                  <View className="flex-row" style={{ gap: 12 }}>
                    <IconTile icon={Tag} color={palette.brakes} />
                    <View style={{ flex: 1 }}>
                      <Text variant="caption" style={{ color: colors.textSecondary }}>
                        {p.workshopName ?? t('offerLabel')}
                      </Text>
                      <Text weight={600} style={{ fontSize: 17, marginTop: 2 }}>
                        {p.title}
                      </Text>
                      {p.body ? <Text style={{ color: colors.textSecondary, marginTop: 4, fontSize: 15 }}>{p.body}</Text> : null}
                    </View>
                  </View>
                </Card>
              ))}
            </>
          ) : null}

          {(news.data ?? []).length > 0 ? (
            <>
              <SectionHeader label={t('warshaNewsLabel')} />
              {news.data!.map((n) => (
                <Card key={n.id}>
                  <View className="flex-row" style={{ gap: 12 }}>
                    <IconTile icon={Megaphone} color={palette.ac} />
                    <View style={{ flex: 1 }}>
                      <Text weight={600} style={{ fontSize: 17 }}>
                        {n.title}
                      </Text>
                      {n.body ? <Text style={{ color: colors.textSecondary, marginTop: 4, fontSize: 15 }}>{n.body}</Text> : null}
                    </View>
                  </View>
                </Card>
              ))}
            </>
          ) : null}
        </View>
      </ScrollView>
    </View>
  );
}

/** Card title row: small icon + headline, optional trailing element or chevron. */
function CardHeading({ icon, title, right, chevron }: { icon: AppIcon; title: string; right?: ReactNode; chevron?: boolean }) {
  const { colors } = useTheme();
  return (
    <View className="flex-row items-center" style={{ gap: 8 }}>
      <Icon icon={icon} size={20} color={colors.textPrimary} weight="fill" />
      <Text weight={600} numberOfLines={1} style={{ flex: 1, fontSize: 17 }}>
        {title}
      </Text>
      {right}
      {chevron ? <Icon icon={CaretRight} size={16} color={colors.textTertiary} directional /> : null}
    </View>
  );
}

function VehicleCard({ vehicle, count }: { vehicle: VehicleDto; count: number }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const plate = splitPlateNumber(vehicle.plateNumber);
  return (
    <Card onPress={() => router.push({ pathname: '/customer/vehicles/[id]', params: { id: vehicle.id! } })}>
      <CardHeading icon={Car} title={t('yourFleetLabel')} chevron />
      <View className="flex-row items-end" style={{ gap: 12, marginTop: 12 }}>
        <View style={{ flex: 1 }}>
          <Text variant="title2" numberOfLines={2}>
            {vehicleTitleWithYear(vehicle)}
          </Text>
          {vehicle.mileage != null ? (
            <View className="flex-row items-baseline" style={{ gap: 6, marginTop: 6 }}>
              <Text variant="number" style={{ fontSize: 30, lineHeight: 36 }}>
                {localizeDigits(vehicle.mileage.toLocaleString('en-US'))}
              </Text>
              <Text weight={500} style={{ color: colors.textSecondary, fontSize: 15 }}>
                {t('km')}
              </Text>
            </View>
          ) : null}
        </View>
        {plate.letters || plate.numbers ? <PlateBadge letters={plate.letters} numbers={plate.numbers} bandColor={PLATE_BAND_COLOR.PRIVATE} scale={0.8} /> : null}
      </View>
      {count > 1 ? (
        <PressScale haptic={false} accessibilityRole="link" onPress={() => router.push('/customer/vehicles')} style={{ alignSelf: 'flex-start', marginTop: 12, paddingVertical: 4 }}>
          <Text weight={600} style={{ fontSize: 15, textDecorationLine: 'underline' }}>
            {t('viewAll')} ({localizeDigits(count)})
          </Text>
        </PressScale>
      ) : null}
    </Card>
  );
}

function UpcomingBookingCard({ booking }: { booking: BookingDto }) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const cancel = useMutation({
    mutationFn: () => postBookingIdCancel(booking.id!),
    onSuccess: () => {
      toast.success(t('bookingCancelled'));
      void refresh('bookings');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });
  const details = [booking.serviceName ?? t('workshopServiceFallback'), booking.workshopName ?? t('workshopFallbackTitle')].join(listComma(i18n.language));
  return (
    <Card onPress={() => router.push({ pathname: '/customer/bookings/[id]', params: { id: booking.id! } })}>
      <CardHeading icon={CalendarCheck} title={t('upcomingLabel')} right={<StatusChip status={booking.status ?? ''} size="small" />} />
      <Text variant="title2" style={{ marginTop: 12 }}>
        {formatBookingWhen(booking, t)}
      </Text>
      <Text style={{ color: colors.textSecondary, marginTop: 2, fontSize: 15 }}>{details}</Text>
      {canCancelBooking(booking) ? (
        <View style={{ marginTop: 14 }}>
          <AppButton variant="outline" size="small" text={t('cancel')} loading={cancel.isPending} onPress={() => confirmCancelBooking(t, () => cancel.mutate())} />
        </View>
      ) : null}
    </Card>
  );
}
