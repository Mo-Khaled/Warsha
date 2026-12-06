/**
 * My jobs and job progress. The detail is a three-step tracker (car at the
 * workshop, in progress, ready for pickup) with the technician's notes and
 * photos under the current step, and "write a review" once it is done.
 * Logic is the port of my_jobs_screen.dart and job_detail_screen.dart.
 */
import { ScrollView, View } from 'react-native';
import { Image } from 'expo-image';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useGetJobId, useGetJobMy, useGetReviewMy, type JobDto } from '@warsha/api';
import {
  AppButton,
  BottomActionBar,
  Card,
  Divider,
  ErrorView,
  IconTile,
  JobTracker,
  LoadingView,
  QueryList,
  Screen,
  StatusChip,
  Text,
  useStatusLabel,
  type TrackerStep,
} from '@/components/ui';
import { Car, FlagCheckered, Receipt, Star, Wrench } from '@/components/ui/icons';
import { localizeDigits } from '@/lib/locale';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { useTheme } from '@/theme/ThemeProvider';
import { formatDate, formatTime, timeAgo } from './shared';

/** "Sat, 5 Dec 2026 · 10:24 AM" from an ISO timestamp. */
const dateTime = (iso?: string | null) => {
  if (!iso) return undefined;
  const d = new Date(iso);
  return `${formatDate(iso)} · ${formatTime(`${d.getHours()}:${String(d.getMinutes()).padStart(2, '0')}`)}`;
};

export function MyJobsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const jobs = useGetJobMy();
  return (
    <Screen title={t('myJobs')}>
      <QueryList
        query={jobs}
        data={jobs.data}
        keyExtractor={(j) => j.id!}
        empty={{ icon: Wrench, message: t('noJobs') }}
        renderItem={({ item: j }) => (
          <Card onPress={() => router.push({ pathname: '/customer/jobs/[id]', params: { id: j.id! } })}>
            <View className="flex-row items-center" style={{ gap: 10 }}>
              {j.status ? <StatusChip status={j.status} size="small" /> : null}
              <Text style={{ flex: 1, textAlign: 'right', color: colors.textSecondary, fontSize: 14 }} numberOfLines={1}>
                {formatDate(j.createdAt)}
              </Text>
            </View>
            <Text variant="headline" style={{ marginTop: 12 }} numberOfLines={1}>
              {j.vehicleInfo ?? t('vehicle')}
            </Text>
          </Card>
        )}
      />
    </Screen>
  );
}

/** WAITING -> 0 (car received), IN_PROGRESS -> 1, COMPLETED -> all done. */
function currentStep(status?: string | null) {
  const s = (status ?? '').toUpperCase();
  return s === 'COMPLETED' ? 3 : s === 'IN_PROGRESS' ? 1 : 0;
}

export function JobDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const statusLabel = useStatusLabel();
  const job = useGetJobId(id);
  const myReviews = useGetReviewMy();

  if (job.isPending) return <Screen title={t('jobDetails')}><LoadingView /></Screen>;
  if (job.isError) return <Screen title={t('jobDetails')}><ErrorView error={job.error} onRetry={() => void job.refetch()} /></Screen>;
  const j = job.data;
  const reviewed = (myReviews.data ?? []).some((r) => r.bookingId === j.bookingId);
  const canReview = j.status === 'COMPLETED' && !!j.bookingId && !reviewed;
  const current = currentStep(j.status);
  const done = current === 3;
  const updates = <JobUpdates job={j} />;

  const steps: TrackerStep[] = [
    { key: 'received', icon: Car, title: t('jobStepReceived'), subtitle: current === 0 ? `${dateTime(j.createdAt) ?? ''}\n${t('jobStepWaiting')}`.trim() : dateTime(j.createdAt), detail: updates },
    { key: 'progress', icon: Wrench, title: t('inProgress'), subtitle: j.startedAt ? `${t('startedLabel')} ${dateTime(j.startedAt)}` : undefined, detail: updates },
    { key: 'ready', icon: FlagCheckered, title: t('jobStepReady'), subtitle: dateTime(j.completedAt) ?? t('jobStepReadyHint') },
  ];

  return (
    <Screen
      title={t('jobDetails')}
      scroll
      padding={20}
      footer={
        canReview ? (
          <BottomActionBar>
            {/* Flutter opened this without the booking id, so the review always failed. */}
            <AppButton icon={Star} text={t('writeAReview')} onPress={() => router.push({ pathname: '/customer/reviews/write', params: { bookingId: j.bookingId! } })} />
          </BottomActionBar>
        ) : undefined
      }
    >
      <View style={{ gap: 18 }}>
        <View>
          {j.vehicleInfo ? <Text style={{ fontSize: 16, color: colors.textSecondary }}>{j.vehicleInfo}</Text> : null}
          <Text variant="largeTitle" accessibilityRole="header" style={{ marginTop: 2 }}>
            {statusLabel(j.status ?? '')}
          </Text>
        </View>
        <Card>
          <JobTracker steps={steps} current={current} />
        </Card>
        {done && j.finalPriceEgp != null ? <InvoiceCard job={j} /> : null}
        {done && hasUpdates(j) ? (
          <Card>
            <Text variant="headline" style={{ marginBottom: 12 }}>
              {t('technicianNotes')}
            </Text>
            {updates}
          </Card>
        ) : null}
      </View>
    </Screen>
  );
}

/** "EGP 1,250.5" / "١٬٢٥٠٫٥ ج.م". */
export const formatEgp = (n: number) => localizeDigits(n.toLocaleString('en-US', { maximumFractionDigits: 2 }));

/**
 * The job's invoice: what was done, where, on which car and for how much.
 * Shown to the customer and the owner once the job is completed.
 */
export function InvoiceCard({ job: j, showNote = true }: { job: JobDto; showNote?: boolean }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const rows: [string, string | null | undefined][] = [
    [t('invoiceWorkshop'), j.workshopName],
    [t('invoiceService'), j.serviceName ? localizeServiceName(j.serviceName) : null],
    [t('invoiceVehicle'), j.vehicleInfo],
    [t('invoiceDate'), j.completedAt ? formatDate(j.completedAt) : null],
  ];
  return (
    <Card>
      <View className="flex-row items-center" style={{ gap: 10, marginBottom: 12 }}>
        <IconTile icon={Receipt} color={colors.accent} />
        <Text variant="headline" style={{ flex: 1 }}>
          {t('invoice')}
        </Text>
      </View>
      {rows
        .filter(([, v]) => !!v)
        .map(([label, value]) => (
          <View key={label} className="flex-row" style={{ gap: 12, paddingVertical: 6 }}>
            <Text style={{ fontSize: 15, color: colors.textSecondary }}>{label}</Text>
            <View style={{ flex: 1, alignItems: 'flex-end' }}>
              <Text weight={500} style={{ fontSize: 15 }} numberOfLines={2}>
                {value}
              </Text>
            </View>
          </View>
        ))}
      <Divider />
      <View className="flex-row items-center" style={{ gap: 12, paddingTop: 12 }}>
        <Text variant="headline" style={{ flex: 1 }}>
          {t('invoiceTotal')}
        </Text>
        <Text weight={700} style={{ fontSize: 22 }}>
          {t('priceEgp', { n: formatEgp(j.finalPriceEgp ?? 0) })}
        </Text>
      </View>
      {showNote ? <Text style={{ color: colors.textTertiary, fontSize: 13, lineHeight: 18, marginTop: 10 }}>{t('invoiceNote')}</Text> : null}
    </Card>
  );
}

const hasUpdates = (j: JobDto) => (j.notes ?? []).length > 0 || (j.photos ?? []).length > 0;

/** Technician notes (newest first) and photos, in a shaded box under the current step. */
function JobUpdates({ job: j }: { job: JobDto }) {
  const { colors } = useTheme();
  const { t } = useTranslation();
  if (!hasUpdates(j)) return null;
  const notes = [...(j.notes ?? [])].sort((a, b) => (b.createdAt ?? '').localeCompare(a.createdAt ?? ''));
  return (
    <View style={{ gap: 12, padding: 14, borderRadius: 16, backgroundColor: colors.cardHighlight }}>
      {notes.map((n) => (
        <View key={n.id}>
          <Text style={{ fontSize: 13, color: colors.textSecondary }}>
            {t('technicianNotes')} · {timeAgo(n.createdAt)}
          </Text>
          <Text style={{ fontSize: 16, lineHeight: 23, marginTop: 2 }}>{n.content}</Text>
        </View>
      ))}
      {(j.photos ?? []).length ? (
        <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 8 }}>
          {j.photos!.map((uri) => (
            <Image key={uri} source={{ uri }} style={{ width: 96, height: 72, borderRadius: 12 }} contentFit="cover" />
          ))}
        </ScrollView>
      ) : null}
    </View>
  );
}
