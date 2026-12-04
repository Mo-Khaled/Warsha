/**
 * Port of owner_dashboard_screen.dart: greeting, open/closed switch,
 * approval and missing-location banners, rating stats, quick actions and
 * CSV export. Shows "create your workshop" when the owner has none yet.
 */
import { useCallback, useState } from 'react';
import { RefreshControl, ScrollView, Switch, View } from 'react-native';
import { router, useFocusEffect, type Href } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import {
  getExportBookings,
  getExportJobs,
  getExportReviews,
  postWorkshopIdResubmit,
  postWorkshopIdToggleOpen,
  useGetNotification,
  type WorkshopDto,
} from '@warsha/api';
import { AppButton, Card, ErrorView, ListRow, LoadingView, NotificationBell, Screen, SectionHeader, Text, toast, type IconName } from '@/components/ui';
import { shareCsv } from '@/lib/csv';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { refresh } from '@/lib/refresh';
import { withAlpha } from '@/theme/color';
import { useTheme } from '@/theme/ThemeProvider';
import { useMyWorkshop } from '../api';
import { approvalBanner, isMissingLocation } from '../logic';

const EXPORTS = [
  { key: 'bookingsCsv', icon: 'calendar-today', file: 'bookings.csv', fetch: getExportBookings },
  { key: 'jobsCsv', icon: 'build', file: 'jobs.csv', fetch: getExportJobs },
  { key: 'reviewsCsv', icon: 'star-outline', file: 'reviews.csv', fetch: getExportReviews },
] as const;

export function OwnerDashboardScreen() {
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

  return (
    <Screen
      showBack={false}
      actions={<NotificationBell unreadCount={unread} onPress={() => router.push('/workshop/notifications')} />}
    >
      {workshop.isPending ? (
        <LoadingView />
      ) : workshop.isError ? (
        <ErrorView error={workshop.error} onRetry={() => void workshop.refetch()} />
      ) : workshop.data == null ? (
        <NoWorkshop />
      ) : (
        <ScrollView
          contentContainerStyle={{ padding: 20, gap: 16, paddingBottom: 40 }}
          refreshControl={<RefreshControl refreshing={workshop.isRefetching} onRefresh={() => void workshop.refetch()} />}
        >
          <Dashboard w={workshop.data} />
        </ScrollView>
      )}
    </Screen>
  );
}

function NoWorkshop() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', padding: 32, gap: 12 }}>
      <MaterialIcons name="store" size={64} color={colors.secondary} />
      <Text variant="titleLarge" weight={800} style={{ textAlign: 'center' }}>
        {t('noWorkshopYet')}
      </Text>
      <Text style={{ color: colors.textMuted, textAlign: 'center' }}>{t('noWorkshopYetSubtitle')}</Text>
      <View style={{ alignSelf: 'stretch', marginTop: 12 }}>
        <AppButton icon="add-business" text={t('createWorkshop')} onPress={() => router.push('/workshop/setup')} />
      </View>
    </View>
  );
}

function Dashboard({ w }: { w: WorkshopDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [exportOpen, setExportOpen] = useState(false);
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
  const actions: { icon: IconName; label: string; href: Href }[] = [
    { icon: 'edit', label: t('editWorkshop'), href: '/workshop/setup' },
    { icon: 'access-time', label: t('workingHours'), href: '/workshop/working-hours' },
    { icon: 'storefront', label: t('manageBranches'), href: '/workshop/branches' },
    { icon: 'star-outline', label: t('reviews'), href: '/workshop/reviews' },
    { icon: 'campaign', label: t('promotions'), href: '/workshop/promotions' },
  ];

  return (
    <>
      <View style={{ gap: 6 }}>
        <Text variant="headlineSmall" weight={800}>
          {t('welcomeOwner')} {w.ownerName ?? ''}
        </Text>
        <View className="flex-row items-center" style={{ gap: 10 }}>
          <Text style={{ color: colors.textMuted, flexShrink: 1 }}>{w.name}</Text>
          <Text weight={700} style={{ color: w.isOpen ? colors.success : colors.error, fontSize: 12 }}>
            {w.isOpen ? t('open') : t('closed')}
          </Text>
          <Switch
            value={!!w.isOpen}
            disabled={toggleOpen.isPending}
            onValueChange={() => toggleOpen.mutate()}
            accessibilityLabel={w.isOpen ? t('open') : t('closed')}
            trackColor={{ true: withAlpha(colors.secondary, 0.5), false: colors.border }}
          />
        </View>
      </View>

      {banner ? (
        <View style={{ gap: 10 }}>
          <Notice tone={banner.tone} icon={banner.icon} message={w.latestApprovalNotes || t(banner.fallbackKey)} />
          {banner.action === 'contactUs' ? <AppButton outlined icon="support-agent" text={t('contactUs')} onPress={() => router.push('/support/contact')} /> : null}
          {banner.action === 'editAndResubmit' ? (
            <>
              <AppButton icon="edit" text={t('editWorkshop')} onPress={() => router.push('/workshop/setup')} />
              <AppButton icon="send" text={t('resubmitForReview')} backgroundColor={colors.pendingAmber} loading={resubmit.isPending} onPress={() => resubmit.mutate()} />
            </>
          ) : null}
        </View>
      ) : null}

      {isMissingLocation(w) ? <Notice tone="warning" icon="location-off" message={t('missingLocationBanner')} /> : null}

      <View className="flex-row" style={{ gap: 12 }}>
        <Stat icon="star" color={colors.amber} value={localizeDigits((w.ratingAverage ?? 0).toFixed(1))} label={t('avgRating')} />
        <Stat icon="chat-bubble-outline" color={colors.secondary} value={localizeDigits(w.reviewCount ?? 0)} label={t('reviews')} />
      </View>

      <SectionHeader label={t('quickActions')} />
      <Card style={{ paddingVertical: 4 }}>
        {actions.map((a) => (
          <ListRow key={a.label} icon={a.icon} title={a.label} onPress={() => router.push(a.href)} />
        ))}
        <ListRow icon="ios-share" title={t('exportData')} onPress={() => setExportOpen((o) => !o)} />
        {exportOpen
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
      </Card>
    </>
  );
}

function Notice({ tone, icon, message }: { tone: 'error' | 'warning'; icon: IconName; message: string }) {
  const { colors } = useTheme();
  const color = tone === 'error' ? colors.error : colors.pendingAmber;
  return (
    <View className="flex-row" style={{ gap: 12, padding: 14, borderRadius: 16, borderWidth: 1, borderColor: withAlpha(color, 0.4), backgroundColor: withAlpha(color, 0.1) }}>
      <MaterialIcons name={icon} size={18} color={color} />
      <Text style={{ color, fontSize: 13, flex: 1 }}>{message}</Text>
    </View>
  );
}

function Stat({ icon, color, value, label }: { icon: IconName; color: string; value: string; label: string }) {
  const { colors } = useTheme();
  return (
    <Card style={{ flex: 1 }}>
      <MaterialIcons name={icon} size={20} color={color} />
      <Text weight={800} style={{ fontSize: 28, marginTop: 8 }}>
        {value}
      </Text>
      <Text style={{ color: colors.textTertiary, fontSize: 12 }}>{label}</Text>
    </Card>
  );
}
