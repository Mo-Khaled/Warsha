/**
 * Owner home: today's date over the workshop name with the bell, approval
 * state (a verified strip, or the notice and its actions), an inverted card
 * with the requests waiting for a reply, stats, today's schedule, the
 * open/closed switch, quick actions and CSV export. Shows "create your
 * workshop" when the owner has none yet. Port of owner_dashboard_screen.dart.
 */
import { useCallback, useState, type ReactNode } from 'react';
import { RefreshControl, ScrollView, Switch, View } from 'react-native';
import { router, useFocusEffect, type Href } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useMutation } from '@tanstack/react-query';
import {
  getExportBookings,
  getExportJobs,
  getExportReviews,
  postWorkshopIdResubmit,
  postWorkshopIdToggleOpen,
  useGetJobWorkshop,
  useGetNotification,
  useGetSubscriptionFeatures,
  type BookingDto,
  type WorkshopDto,
} from '@warsha/api';
import {
  AppButton,
  Card,
  Divider,
  ErrorView,
  Icon,
  ListGroup,
  ListRow,
  LoadingView,
  NotificationBell,
  SectionHeader,
  StatusChip,
  TAB_BAR_SPACE,
  Text,
  toast,
  type AppIcon,
} from '@/components/ui';
import {
  CalendarCheck,
  Clock,
  Export,
  MapPin,
  Megaphone,
  PencilSimple,
  Plus,
  Prohibit,
  SealCheck,
  Star,
  Storefront,
  Warning,
  XCircle,
  Wrench,
  Lifebuoy,
  PaperPlaneRight,
} from '@/components/ui/icons';
import { shareCsv } from '@/lib/csv';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { withAlpha } from '@/theme/color';
import { useTheme } from '@/theme/ThemeProvider';
import { formatDate, formatTime } from '@/features/customer/screens/shared';
import { useBookingRequests, useMyWorkshop } from '../api';
import { approvalBanner, isMissingLocation } from '../logic';

const EXPORTS = [
  { key: 'bookingsCsv', icon: CalendarCheck, file: 'bookings.csv', fetch: getExportBookings },
  { key: 'jobsCsv', icon: Wrench, file: 'jobs.csv', fetch: getExportJobs },
  { key: 'reviewsCsv', icon: Star, file: 'reviews.csv', fetch: getExportReviews },
] as const;

const BANNER_ICONS: Record<string, AppIcon> = { cancel: XCircle, block: Prohibit, 'edit-note': PencilSimple, 'warning-amber': Warning };

/** Local "YYYY-MM-DD" for today, to match booking dates. */
const todayIso = () => {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
};

export function OwnerDashboardScreen() {
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const workshop = useMyWorkshop();
  const notifications = useGetNotification();
  const unread = (notifications.data ?? []).filter((n) => !n.isRead).length;

  // An admin may approve, reject or suspend the workshop while the owner is
  // elsewhere; Flutter reloaded whenever the dashboard came back into view.
  const { refetch } = workshop;
  useFocusEffect(
    useCallback(() => {
      void refetch();
    }, [refetch]),
  );

  const bell = <NotificationBell unreadCount={unread} onPress={() => router.push('/workshop/notifications')} />;
  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      {workshop.isPending ? (
        <LoadingView />
      ) : workshop.isError ? (
        <ErrorView error={workshop.error} onRetry={() => void workshop.refetch()} />
      ) : workshop.data == null ? (
        <>
          <View className="flex-row justify-end" style={{ paddingHorizontal: 20, paddingTop: 8 }}>
            {bell}
          </View>
          <NoWorkshop />
        </>
      ) : (
        <ScrollView
          contentContainerStyle={{ padding: 20, gap: 12, paddingBottom: TAB_BAR_SPACE + insets.bottom }}
          refreshControl={<RefreshControl refreshing={workshop.isRefetching} onRefresh={() => void workshop.refetch()} tintColor={colors.textSecondary} />}
        >
          <Dashboard w={workshop.data} bell={bell} />
        </ScrollView>
      )}
    </View>
  );
}

function NoWorkshop() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', padding: 32, gap: 12 }}>
      <Icon icon={Storefront} size={56} color={colors.textTertiary} />
      <Text variant="title2" weight={700} style={{ textAlign: 'center' }}>
        {t('noWorkshopYet')}
      </Text>
      <Text style={{ color: colors.textSecondary, textAlign: 'center' }}>{t('noWorkshopYetSubtitle')}</Text>
      <View style={{ alignSelf: 'stretch', marginTop: 12 }}>
        <AppButton icon={Plus} text={t('createWorkshop')} onPress={() => router.push('/workshop/setup')} />
      </View>
    </View>
  );
}

function Dashboard({ w, bell }: { w: WorkshopDto; bell: ReactNode }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const requests = useBookingRequests();
  const jobs = useGetJobWorkshop();
  const [exportOpen, setExportOpen] = useState(false);
  // Export is a paid feature: free owners see it, but it leads to the plans.
  const features = useGetSubscriptionFeatures();
  const canExport = features.data?.canExportData === true;
  const onError = (e: unknown) => toast.error(errorMessage(e, t));

  const toggleOpen = useMutation({ mutationFn: () => postWorkshopIdToggleOpen(w.id!), onSuccess: () => void refresh('workshop'), onError });
  const resubmit = useMutation({
    mutationFn: () => postWorkshopIdResubmit(w.id!),
    onSuccess: () => {
      toast.success(t('resubmitted'));
      void refresh('workshop');
    },
    onError,
  });
  const exportCsv = useMutation({
    mutationFn: async (item: (typeof EXPORTS)[number]) => {
      const bytes = (await item.fetch({ responseType: 'arraybuffer' })) as unknown as ArrayBuffer;
      await shareCsv(bytes, item.file);
    },
    onError,
  });

  const banner = approvalBanner(w.approvalStatus);
  const pending = (requests.data ?? []).filter((b) => b.status === 'PENDING').length;
  const inWorkshop = (jobs.data ?? []).filter((j) => j.status === 'WAITING' || j.status === 'IN_PROGRESS').length;
  const today = todayIso();
  const schedule = (requests.data ?? [])
    .filter((b) => b.bookingDate?.slice(0, 10) === today && b.status !== 'CANCELLED' && b.status !== 'REJECTED')
    .sort((a, b) => (a.bookingTime ?? '').localeCompare(b.bookingTime ?? ''));
  const actions: { icon: AppIcon; label: string; href: Href }[] = [
    { icon: PencilSimple, label: t('editWorkshop'), href: '/workshop/setup' },
    { icon: Clock, label: t('workingHours'), href: '/workshop/working-hours' },
    { icon: Storefront, label: t('manageBranches'), href: '/workshop/branches' },
    { icon: Star, label: t('reviews'), href: '/workshop/reviews' },
    { icon: Megaphone, label: t('promotions'), href: '/workshop/promotions' },
  ];

  return (
    <>
      <View className="flex-row items-end" style={{ gap: 12, marginBottom: 4 }}>
        <View style={{ flex: 1 }}>
          <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{formatDate(today)}</Text>
          <Text accessibilityRole="header" variant="largeTitle" numberOfLines={2}>
            {w.name}
          </Text>
        </View>
        <View style={{ marginBottom: 4 }}>{bell}</View>
      </View>

      {banner ? (
        <View style={{ gap: 10 }}>
          <Notice tone={banner.tone} icon={BANNER_ICONS[banner.icon] ?? Warning} message={w.latestApprovalNotes || t(banner.fallbackKey)} />
          {banner.action === 'contactUs' ? <AppButton variant="neutral" icon={Lifebuoy} text={t('contactUs')} onPress={() => router.push('/support/contact')} /> : null}
          {banner.action === 'editAndResubmit' ? (
            <>
              <AppButton variant="neutral" icon={PencilSimple} text={t('editWorkshop')} onPress={() => router.push('/workshop/setup')} />
              <AppButton icon={PaperPlaneRight} text={t('resubmitForReview')} loading={resubmit.isPending} onPress={() => resubmit.mutate()} />
            </>
          ) : null}
        </View>
      ) : (
        <Card padding={14}>
          <View className="flex-row items-center" style={{ gap: 10 }}>
            <Icon icon={SealCheck} size={20} color={colors.success} weight="fill" />
            <Text weight={600} style={{ flex: 1, fontSize: 15 }}>
              {t('workshopVerified')}
            </Text>
          </View>
        </Card>
      )}

      {isMissingLocation(w) ? <Notice tone="warning" icon={MapPin} message={t('missingLocationBanner')} /> : null}

      <Card inverted padding={20}>
        <Text style={{ color: colors.onPrimary, opacity: 0.7, fontSize: 15 }}>{t('awaitingYourReply')}</Text>
        <Text variant="largeTitle" style={{ color: colors.onPrimary, marginTop: 2 }}>
          {t('pendingRequestsCount', { n: localizeDigits(pending) })}
        </Text>
        <View style={{ marginTop: 16 }}>
          <PressableOnInverted label={t('reviewRequests')} onPress={() => router.push('/workshop/requests')} />
        </View>
      </Card>

      <View className="flex-row" style={{ gap: 10 }}>
        <Stat label={t('inWorkshop')} value={localizeDigits(inWorkshop)} />
        <Stat label={t('reviews')} value={localizeDigits(w.reviewCount ?? 0)} />
        <Stat label={t('avgRating')} value={localizeDigits((w.ratingAverage ?? 0).toFixed(1))} icon={Star} />
      </View>

      {schedule.length > 0 ? (
        <>
          <SectionHeader label={t('todaySchedule')} size="large" action={{ label: t('all'), onPress: () => router.push('/workshop/requests') }} />
          <Card padding={0} style={{ paddingHorizontal: 16 }}>
            {schedule.map((b, i) => (
              <View key={b.id}>
                {i > 0 ? <Divider /> : null}
                <ScheduleRow booking={b} />
              </View>
            ))}
          </Card>
        </>
      ) : null}

      <SectionHeader label={t('quickActions')} />
      <ListGroup>
        <ListRow
          icon={Storefront}
          iconColor={w.isOpen ? colors.success : undefined}
          title={t('acceptingBookings')}
          subtitle={w.isOpen ? t('open') : t('closed')}
          right={
            <Switch
              value={!!w.isOpen}
              disabled={toggleOpen.isPending}
              onValueChange={() => toggleOpen.mutate()}
              accessibilityLabel={t('acceptingBookings')}
              trackColor={{ true: colors.accent, false: colors.cardHighlightStrong }}
            />
          }
        />
        {actions.map((a) => (
          <ListRow key={a.label} icon={a.icon} title={a.label} onPress={() => router.push(a.href)} />
        ))}
        <ListRow
          icon={Export}
          title={t('exportData')}
          subtitle={canExport ? undefined : t('exportProOnly')}
          onPress={() => (canExport ? setExportOpen((o) => !o) : router.push('/subscription/plans'))}
        />
        {exportOpen && canExport
          ? EXPORTS.map((item) => (
              <ListRow
                key={item.key}
                icon={item.icon}
                title={t(item.key)}
                subtitle={exportCsv.isPending && exportCsv.variables?.key === item.key ? t('loading') : undefined}
                onPress={() => exportCsv.mutate(item)}
              />
            ))
          : null}
      </ListGroup>
    </>
  );
}

/** Full-width pill in the page colour, for use on an inverted card. */
function PressableOnInverted({ label, onPress }: { label: string; onPress: () => void }) {
  const { colors } = useTheme();
  return (
    <AppButton text={label} onPress={onPress} variant="neutral" style={{ backgroundColor: colors.background }} />
  );
}

function ScheduleRow({ booking: b }: { booking: BookingDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <View className="flex-row items-center" style={{ gap: 14, paddingVertical: 14 }}>
      <Text weight={700} style={{ fontSize: 16, minWidth: 64 }}>
        {formatTime(b.bookingTime)}
      </Text>
      <View style={{ flex: 1 }}>
        <Text weight={600} style={{ fontSize: 16 }} numberOfLines={1}>
          {b.vehicleInfo || b.customerName || t('customer')}
        </Text>
        <Text style={{ color: colors.textSecondary, fontSize: 14 }} numberOfLines={1}>
          {b.serviceName ? localizeServiceName(b.serviceName) : t('service')}
        </Text>
      </View>
      {b.status ? <StatusChip status={b.status} size="small" /> : null}
    </View>
  );
}

function Notice({ tone, icon, message }: { tone: 'error' | 'warning'; icon: AppIcon; message: string }) {
  const { colors } = useTheme();
  const color = tone === 'error' ? colors.error : colors.warning;
  return (
    <View className="flex-row" style={{ gap: 12, padding: 14, borderRadius: 18, backgroundColor: withAlpha(color, 0.12) }}>
      <Icon icon={icon} size={20} color={color} weight="fill" />
      <Text weight={500} style={{ color, fontSize: 14, lineHeight: 20, flex: 1 }}>
        {message}
      </Text>
    </View>
  );
}

function Stat({ label, value, icon }: { label: string; value: string; icon?: AppIcon }) {
  const { colors } = useTheme();
  return (
    <Card style={{ flex: 1 }} padding={14}>
      <Text style={{ color: colors.textSecondary, fontSize: 13 }} numberOfLines={1}>
        {label}
      </Text>
      <View className="flex-row items-center" style={{ gap: 4, marginTop: 4 }}>
        <Text weight={700} style={{ fontSize: 26 }}>
          {value}
        </Text>
        {icon ? <Icon icon={icon} size={16} color={colors.warning} weight="fill" /> : null}
      </View>
    </Card>
  );
}
