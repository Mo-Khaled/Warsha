/**
 * Ports of booking_requests_screen.dart, workshop_jobs_screen.dart and
 * job_detail_owner_screen.dart.
 */
import { useState } from 'react';
import { RefreshControl, ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { patchJobIdStatus, postBookingIdConfirm, postBookingIdReject, postJobIdNotes, useGetJobId, useGetJobWorkshop } from '@warsha/api';
import {
  ActionButton,
  AppButton,
  AppTextField,
  Card,
  ErrorView,
  InfoRow,
  LoadingView,
  QueryList,
  Screen,
  SectionHeader,
  StatusBadge,
  Text,
  toast,
} from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { formatBookingWhen, formatDate, timeAgo } from '@/features/customer/screens/shared';
import { useBookingRequests } from '../api';

const dateTime = (iso?: string | null) => (iso ? `${formatDate(iso)} ${new Date(iso).toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' })}` : undefined);

export function BookingRequestsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const requests = useBookingRequests();
  const onError = (e: unknown) => toast.error(errorMessage(e, t));
  const onSuccess = () => void refresh('bookings');
  const confirm = useMutation({ mutationFn: (id: string) => postBookingIdConfirm(id), onSuccess, onError });
  const reject = useMutation({ mutationFn: (id: string) => postBookingIdReject(id), onSuccess, onError });
  const busy = confirm.isPending || reject.isPending;

  return (
    <Screen showBack={false} title={t('bookingRequests')}>
      <QueryList
        query={requests}
        data={requests.data}
        keyExtractor={(b) => b.id!}
        empty={{ icon: 'calendar-today', message: t('noBookings') }}
        renderItem={({ item: b }) => (
          <Card>
            <View className="flex-row items-center justify-between" style={{ gap: 8 }}>
              <Text weight={700} style={{ flex: 1 }} numberOfLines={1}>
                {b.customerName ?? t('customer')}
              </Text>
              <StatusBadge status={b.status ?? ''} />
            </View>
            <Text style={{ color: colors.textMuted, marginTop: 8 }}>{b.serviceName ? localizeServiceName(b.serviceName) : t('service')}</Text>
            {b.vehicleInfo ? <Text style={{ color: colors.textTertiary, marginTop: 4 }}>{b.vehicleInfo}</Text> : null}
            <Text style={{ color: colors.textMuted, marginTop: 4 }}>{formatBookingWhen(b, t)}</Text>
            {b.notes ? <Text style={{ color: colors.textSecondary, marginTop: 4 }}>{b.notes}</Text> : null}
            {b.status === 'PENDING' ? (
              <View className="flex-row" style={{ gap: 12, marginTop: 14 }}>
                <ActionButton label={t('reject')} color={colors.error} disabled={busy} onPress={() => reject.mutate(b.id!)} />
                <ActionButton label={t('confirm')} color={colors.success} disabled={busy} onPress={() => confirm.mutate(b.id!)} />
              </View>
            ) : null}
          </Card>
        )}
      />
    </Screen>
  );
}

export function WorkshopJobsScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const jobs = useGetJobWorkshop();
  return (
    <Screen showBack={false} title={t('jobs')}>
      <QueryList
        query={jobs}
        data={jobs.data}
        keyExtractor={(j) => j.id!}
        empty={{ icon: 'build', message: t('noJobs') }}
        renderItem={({ item: j }) => (
          <Card onPress={() => router.push({ pathname: '/workshop/jobs/[id]', params: { id: j.id! } })}>
            <View className="flex-row items-center justify-between" style={{ gap: 8 }}>
              <Text weight={700} style={{ flex: 1 }} numberOfLines={1}>
                {j.customerName ?? t('customer')}
              </Text>
              <StatusBadge status={j.status ?? ''} />
            </View>
            {j.vehicleInfo ? <Text style={{ color: colors.textMuted, marginTop: 4 }}>{j.vehicleInfo}</Text> : null}
            <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 4 }}>{dateTime(j.createdAt)}</Text>
          </Card>
        )}
      />
    </Screen>
  );
}

export function OwnerJobDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const job = useGetJobId(id);
  const [note, setNote] = useState('');
  const onError = (e: unknown) => toast.error(errorMessage(e, t));

  const status = useMutation({
    mutationFn: (next: 'IN_PROGRESS' | 'COMPLETED') => patchJobIdStatus(id, { status: next }),
    onSuccess: () => void refresh('jobs'),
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
  const submitNote = () => {
    const text = note.trim();
    if (text) addNote.mutate(text);
  };

  if (job.isPending) return <Screen title={t('jobDetails')}><LoadingView /></Screen>;
  if (job.isError) return <Screen title={t('jobDetails')}><ErrorView error={job.error} onRetry={() => void job.refetch()} /></Screen>;
  const j = job.data;
  const open = j.status !== 'COMPLETED' && j.status !== 'CANCELLED';

  return (
    <Screen title={t('jobDetails')}>
      <ScrollView
        keyboardShouldPersistTaps="handled"
        contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}
        refreshControl={<RefreshControl refreshing={job.isRefetching} onRefresh={() => void job.refetch()} tintColor={colors.primary} />}
      >
        <View className="flex-row items-center justify-between" style={{ gap: 12 }}>
          <Text variant="titleLarge" weight={800} style={{ flex: 1 }}>
            {j.customerName ?? t('customer')}
          </Text>
          <StatusBadge status={j.status ?? ''} />
        </View>
        <Card>
          <SectionHeader label={t('jobInfo')} />
          <InfoRow icon="directions-car" label={t('vehicle')} value={j.vehicleInfo ?? '—'} />
          <InfoRow icon="play-arrow" label={t('startedLabel')} value={dateTime(j.startedAt) ?? t('notStarted')} />
          <InfoRow icon="check-circle" label={t('completed')} value={dateTime(j.completedAt) ?? '—'} />
        </Card>

        {j.status === 'WAITING' ? <AppButton text={t('startJob')} loading={status.isPending} onPress={() => status.mutate('IN_PROGRESS')} /> : null}
        {j.status === 'IN_PROGRESS' ? <AppButton text={t('markComplete')} loading={status.isPending} onPress={() => status.mutate('COMPLETED')} /> : null}

        {open ? (
          <View style={{ gap: 8 }}>
            <SectionHeader label={t('addNote')} />
            <AppTextField value={note} onChangeText={setNote} placeholder={t('writeANote')} multiline returnKeyType="done" onSubmitEditing={submitNote} />
            <View style={{ alignSelf: 'flex-end', minWidth: 140 }}>
              <AppButton outlined icon="add" text={t('addNote')} loading={addNote.isPending} disabled={!note.trim()} onPress={submitNote} />
            </View>
          </View>
        ) : null}

        {(j.notes ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('jobNotes')} />
            {j.notes!.map((n) => (
              <Card key={n.id}>
                <Text>{n.content}</Text>
                <Text style={{ color: colors.textTertiary, fontSize: 11, marginTop: 6 }}>{timeAgo(n.createdAt)}</Text>
              </Card>
            ))}
          </>
        ) : null}
      </ScrollView>
    </Screen>
  );
}
