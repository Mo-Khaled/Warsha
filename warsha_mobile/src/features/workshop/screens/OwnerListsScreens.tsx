/**
 * Owner requests, jobs and job status, restyled (redesign 31–33).
 * Requests: large title, new / confirmed / rejected segments, one card per
 * request (when as the headline, customer and car, the service in a pill,
 * reject and accept). Jobs: grouped by status with counts. Job detail: the
 * car as title, the status as large radio cards (forward moves only), a
 * note for the customer, and save in the bottom bar. Ports of
 * booking_requests_screen.dart, workshop_jobs_screen.dart and
 * job_detail_owner_screen.dart.
 */
import { useState } from 'react';
import { RefreshControl, ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useMutation } from '@tanstack/react-query';
import { patchJobIdStatus, postBookingIdConfirm, postBookingIdReject, postJobIdNotes, useGetJobId, useGetJobWorkshop, type BookingDto, type JobDto } from '@warsha/api';
import {
  AppButton,
  AppTextField,
  BottomActionBar,
  Card,
  Divider,
  ErrorView,
  Icon,
  IconTile,
  LargeTitleHeader,
  LoadingView,
  PressScale,
  QueryList,
  Screen,
  SectionHeader,
  SegmentedControl,
  StatusChip,
  TAB_BAR_SPACE,
  Text,
  toast,
  useStatusLabel,
} from '@/components/ui';
import { Car, CaretRight, Check, Wrench, X } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { confirm as confirmAction, formatBookingWhen, formatShortDate, formatTime, timeAgo } from '@/features/customer/screens/shared';
import { InvoiceCard } from '@/features/customer/screens/JobsScreens';
import { useBookingRequests } from '../api';
import { parsePrice } from '../logic';

const clock = (iso?: string | null) => {
  if (!iso) return '';
  const d = new Date(iso);
  return formatTime(`${d.getHours()}:${String(d.getMinutes()).padStart(2, '0')}`);
};

/** "Today 2:00 PM" / "Tomorrow 11:30 AM" / "7 December 10:00 AM". */
function shortWhen(b: BookingDto, t: (k: string) => string): string {
  if (!b.bookingDate) return formatBookingWhen(b, t as never);
  const day = new Date(`${b.bookingDate.slice(0, 10)}T00:00:00`);
  const now = new Date();
  const start = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  const diff = Math.round((day.getTime() - start) / 86_400_000);
  const date = diff === 0 ? t('today') : diff === 1 ? t('tomorrow') : formatShortDate(b.bookingDate);
  const time = formatTime(b.bookingTime);
  return time ? `${date} ${time}` : date;
}

type RequestTab = 'PENDING' | 'CONFIRMED' | 'REJECTED';

export function BookingRequestsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const statusLabel = useStatusLabel();
  const requests = useBookingRequests();
  const [tab, setTab] = useState<RequestTab>('PENDING');
  const onError = (e: unknown) => toast.error(errorMessage(e, t));
  const onSuccess = () => void refresh('bookings');
  const confirm = useMutation({ mutationFn: (id: string) => postBookingIdConfirm(id), onSuccess, onError });
  const reject = useMutation({ mutationFn: (id: string) => postBookingIdReject(id), onSuccess, onError });
  const busy = confirm.isPending || reject.isPending;
  const all = requests.data ?? [];
  const pendingCount = all.filter((b) => b.status === 'PENDING').length;
  // Confirmed includes bookings already in the workshop or done.
  const inTab = (b: BookingDto) =>
    tab === 'PENDING' ? b.status === 'PENDING' : tab === 'REJECTED' ? b.status === 'REJECTED' || b.status === 'CANCELLED' : b.status !== 'PENDING' && b.status !== 'REJECTED' && b.status !== 'CANCELLED';

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <LargeTitleHeader title={t('bookingRequests')} />
      <View style={{ paddingHorizontal: 20, paddingBottom: 12 }}>
        <SegmentedControl<RequestTab>
          options={[
            ['PENDING', pendingCount ? `${t('statusNew')} ${localizeDigits(pendingCount)}` : t('statusNew')],
            ['CONFIRMED', statusLabel('CONFIRMED')],
            ['REJECTED', statusLabel('REJECTED')],
          ]}
          value={tab}
          onChange={setTab}
        />
      </View>
      <QueryList
        query={requests}
        data={all.filter(inTab)}
        keyExtractor={(b) => b.id!}
        contentPadding={20}
        bottomInset={TAB_BAR_SPACE + insets.bottom}
        empty={{ icon: Car, message: t('noBookings') }}
        renderItem={({ item: b }) => (
          <RequestCard
            booking={b}
            busy={busy}
            onReject={() =>
              confirmAction({
                title: t('rejectBookingTitle'),
                message: t('rejectBookingWarning'),
                confirmText: t('reject'),
                cancelText: t('keepLabel'),
                destructive: true,
                onConfirm: () => reject.mutate(b.id!),
              })
            }
            onConfirm={() => confirm.mutate(b.id!)}
            rejecting={reject.isPending && reject.variables === b.id}
            confirming={confirm.isPending && confirm.variables === b.id}
          />
        )}
      />
    </View>
  );
}

function RequestCard({
  booking: b,
  busy,
  onReject,
  onConfirm,
  rejecting,
  confirming,
}: {
  booking: BookingDto;
  busy: boolean;
  onReject: () => void;
  onConfirm: () => void;
  rejecting: boolean;
  confirming: boolean;
}) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const who = [b.customerName ?? t('customer'), b.vehicleInfo].filter(Boolean) as string[];
  return (
    <Card padding={18}>
      <View className="flex-row items-center" style={{ gap: 10 }}>
        <Text style={{ color: colors.textTertiary, fontSize: 13, flex: 1 }}>{b.createdAt ? timeAgo(b.createdAt) : ''}</Text>
        {b.status && b.status !== 'PENDING' ? <StatusChip status={b.status} size="small" /> : null}
      </View>
      <Text variant="title2" weight={700} style={{ marginTop: 6 }}>
        {shortWhen(b, t)}
      </Text>
      <Text style={{ color: colors.textSecondary, fontSize: 15, marginTop: 2 }} numberOfLines={1}>
        {i18n.language === 'ar' ? `‏${who.map((d) => `⁨${d}⁩`).join('، ')}` : who.join(', ')}
      </Text>
      <View style={{ marginTop: 12, paddingHorizontal: 14, paddingVertical: 10, borderRadius: 14, backgroundColor: colors.cardHighlight }}>
        <Text weight={500} style={{ fontSize: 15 }}>
          {b.serviceName ? localizeServiceName(b.serviceName) : t('service')}
        </Text>
        {b.notes ? <Text style={{ color: colors.textSecondary, fontSize: 14, marginTop: 4 }}>{b.notes}</Text> : null}
      </View>
      {b.status === 'PENDING' ? (
        <View className="flex-row" style={{ gap: 10, marginTop: 14 }}>
          <View style={{ flex: 1 }}>
            <AppButton variant="destructive" icon={X} text={t('reject')} disabled={busy} loading={rejecting} onPress={onReject} />
          </View>
          <View style={{ flex: 1.6 }}>
            <AppButton icon={Check} text={t('confirm')} disabled={busy} loading={confirming} onPress={onConfirm} />
          </View>
        </View>
      ) : null}
    </Card>
  );
}

const JOB_GROUPS = ['IN_PROGRESS', 'WAITING', 'COMPLETED'] as const;

export function WorkshopJobsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const statusLabel = useStatusLabel();
  const jobs = useGetJobWorkshop();
  const list = jobs.data ?? [];
  const groups = JOB_GROUPS.map((status) => ({ status, items: list.filter((j) => j.status === status) })).filter((g) => g.items.length > 0);
  const others = list.filter((j) => !JOB_GROUPS.includes(j.status as (typeof JOB_GROUPS)[number]));
  if (others.length) groups.push({ status: 'CANCELLED' as never, items: others });

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <LargeTitleHeader title={t('jobs')} />
      <QueryList
        query={jobs}
        data={groups}
        keyExtractor={(g) => g.status}
        contentPadding={20}
        bottomInset={TAB_BAR_SPACE + insets.bottom}
        itemGap={20}
        empty={{ icon: Wrench, message: t('noJobs') }}
        renderItem={({ item: g }) => (
          <View style={{ gap: 8 }}>
            <Text variant="subhead" weight={600} style={{ color: colors.textSecondary, paddingHorizontal: 4 }}>
              {`${statusLabel(g.status)} (${localizeDigits(g.items.length)})`}
            </Text>
            <Card padding={0} style={{ paddingHorizontal: 16 }}>
              {g.items.map((j, i) => (
                <View key={j.id}>
                  {i > 0 ? <Divider /> : null}
                  <JobRow job={j} />
                </View>
              ))}
            </Card>
          </View>
        )}
      />
    </View>
  );
}

function JobRow({ job: j }: { job: JobDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const when = j.completedAt ?? j.startedAt ?? j.createdAt;
  const whenLabel = j.completedAt ? t('completed') : j.startedAt ? t('startedLabel') : null;
  return (
    <PressScale haptic={false} profile="card" onPress={() => router.push({ pathname: '/workshop/jobs/[id]', params: { id: j.id! } })} accessibilityLabel={j.vehicleInfo ?? j.customerName ?? undefined}>
      <View className="flex-row items-center" style={{ gap: 14, paddingVertical: 14 }}>
        <IconTile icon={Car} color={j.status === 'IN_PROGRESS' ? colors.accent : undefined} />
        <View style={{ flex: 1 }}>
          <Text weight={600} style={{ fontSize: 16 }} numberOfLines={1}>
            {j.vehicleInfo || j.customerName || t('customer')}
          </Text>
          <Text style={{ color: colors.textSecondary, fontSize: 14 }} numberOfLines={1}>
            {[j.vehicleInfo ? j.customerName : null, whenLabel ? `${whenLabel} ${clock(when)}` : formatShortDate(when)].filter(Boolean).join('، ')}
          </Text>
        </View>
        <Icon icon={CaretRight} size={18} color={colors.textTertiary} directional />
      </View>
    </PressScale>
  );
}

type JobStatus = 'WAITING' | 'IN_PROGRESS' | 'COMPLETED';
const STEPS: { status: JobStatus; hint: string }[] = [
  { status: 'WAITING', hint: 'jobStepWaitingHint' },
  { status: 'IN_PROGRESS', hint: 'jobStepInProgressHint' },
  { status: 'COMPLETED', hint: 'jobStepCompletedHint' },
];
/** The API only moves a job forward one step at a time. */
const NEXT: Partial<Record<string, JobStatus>> = { WAITING: 'IN_PROGRESS', IN_PROGRESS: 'COMPLETED' };

export function OwnerJobDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const statusLabel = useStatusLabel();
  const job = useGetJobId(id);
  const [note, setNote] = useState('');
  const [picked, setPicked] = useState<JobStatus | null>(null);
  const [price, setPrice] = useState('');
  const onError = (e: unknown) => toast.error(errorMessage(e, t));

  // The customer didn't come (or the visit fell through) before work began.
  const cancelJob = useMutation({
    mutationFn: () => patchJobIdStatus(id, { status: 'CANCELLED' }),
    onSuccess: () => {
      toast.success(t('jobCancelledToast'));
      void refresh('jobs');
      void refresh('bookings');
    },
    onError,
  });
  const status = useMutation({
    // Completing records the final price: the customer's invoice.
    mutationFn: (next: JobStatus) => patchJobIdStatus(id, { status: next, finalPriceEgp: next === 'COMPLETED' ? parsePrice(price) : undefined }),
    onSuccess: () => {
      setPicked(null);
      setPrice('');
      void refresh('jobs');
    },
    onError,
  });
  const addNote = useMutation({
    mutationFn: (content: string) => postJobIdNotes(id, { content }),
    onSuccess: () => {
      setNote('');
      toast.success(t('noteSaved'));
      void refresh('jobs');
    },
    onError,
  });

  if (job.isPending) return <Screen title={t('jobDetails')}><LoadingView /></Screen>;
  if (job.isError) return <Screen title={t('jobDetails')}><ErrorView error={job.error} onRetry={() => void job.refetch()} /></Screen>;
  const j = job.data;
  const open = j.status !== 'COMPLETED' && j.status !== 'CANCELLED';
  const next = NEXT[j.status ?? ''];
  const text = note.trim();
  const completing = picked === 'COMPLETED' && next === 'COMPLETED';
  const priceOk = !completing || parsePrice(price) != null;
  const save = () => {
    if (picked && picked === next) status.mutate(picked);
    if (text) addNote.mutate(text);
  };
  const canSave = ((!!picked && picked === next) || !!text) && priceOk;

  return (
    <Screen
      title={j.vehicleInfo ?? t('jobDetails')}
      footer={
        open ? (
          <BottomActionBar>
            <AppButton text={t('saveAndNotify')} disabled={!canSave} loading={status.isPending || addNote.isPending} onPress={save} />
          </BottomActionBar>
        ) : undefined
      }
    >
      <ScrollView
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{ padding: 20, gap: 10, paddingBottom: 40 }}
        refreshControl={<RefreshControl refreshing={job.isRefetching} onRefresh={() => void job.refetch()} tintColor={colors.textSecondary} />}
      >
        <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{j.customerName ?? t('customer')}</Text>
        <Text variant="largeTitle" style={{ marginBottom: 6 }}>
          {open ? t('changeStatus') : statusLabel(j.status ?? '')}
        </Text>

        {STEPS.map((s, i) => {
          const currentIndex = STEPS.findIndex((x) => x.status === j.status);
          const selected = (picked ?? j.status) === s.status;
          const enabled = open && (s.status === j.status || s.status === next);
          return (
            <PressScale
              key={s.status}
              haptic
              profile="card"
              disabled={!enabled}
              accessibilityRole="radio"
              accessibilityState={{ selected, disabled: !enabled }}
              onPress={() => setPicked(s.status === j.status ? null : s.status)}
              style={{ opacity: enabled || i <= currentIndex ? 1 : 0.45 }}
            >
              <View
                className="flex-row items-center"
                style={{ gap: 14, padding: 16, borderRadius: 22, backgroundColor: colors.card, borderWidth: 2, borderColor: selected ? colors.textPrimary : 'transparent' }}
              >
                <View
                  style={{
                    width: 26,
                    height: 26,
                    borderRadius: 13,
                    borderWidth: selected ? 0 : 2,
                    borderColor: colors.textTertiary,
                    backgroundColor: selected ? colors.primary : 'transparent',
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}
                >
                  {selected ? <Icon icon={Check} size={15} color={colors.onPrimary} weight="bold" /> : null}
                </View>
                <View style={{ flex: 1 }}>
                  <Text variant="headline" weight={700}>
                    {statusLabel(s.status)}
                  </Text>
                  <Text style={{ color: colors.textSecondary, fontSize: 14, marginTop: 1 }}>{t(s.hint)}</Text>
                </View>
              </View>
            </PressScale>
          );
        })}

        {j.status === 'WAITING' ? (
          <AppButton
            variant="destructive"
            icon={X}
            text={t('customerNoShow')}
            loading={cancelJob.isPending}
            onPress={() =>
              confirmAction({
                title: t('cancelJobTitle'),
                message: t('cancelJobWarning'),
                confirmText: t('cancelJobConfirm'),
                cancelText: t('keepLabel'),
                destructive: true,
                onConfirm: () => cancelJob.mutate(),
              })
            }
            style={{ marginTop: 8 }}
          />
        ) : null}

        {!open && j.finalPriceEgp != null ? <InvoiceCard job={j} showNote={false} /> : null}

        {completing ? (
          <View style={{ marginTop: 8 }}>
            <AppTextField
              label={t('finalPriceLabel')}
              hint={t('finalPriceHint')}
              value={price}
              onChangeText={setPrice}
              keyboardType="decimal-pad"
              placeholder={localizeDigits('0')}
              error={price.trim() && parsePrice(price) == null ? t('jobPriceRequired') : undefined}
            />
          </View>
        ) : null}

        {open ? (
          <View style={{ marginTop: 8 }}>
            <AppTextField label={t('noteForCustomer')} value={note} onChangeText={setNote} placeholder={t('writeANote')} multiline />
          </View>
        ) : null}

        {(j.notes ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('jobNotes')} />
            <Card padding={0} style={{ paddingHorizontal: 16 }}>
              {j.notes!.map((n, i) => (
                <View key={n.id}>
                  {i > 0 ? <Divider /> : null}
                  <View style={{ paddingVertical: 14 }}>
                    <Text style={{ fontSize: 16, lineHeight: 22 }}>{n.content}</Text>
                    <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 4 }}>{timeAgo(n.createdAt)}</Text>
                  </View>
                </View>
              ))}
            </Card>
          </>
        ) : null}
      </ScrollView>
    </Screen>
  );
}
