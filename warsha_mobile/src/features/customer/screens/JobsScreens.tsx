/** Ports of my_jobs_screen.dart and job_detail_screen.dart. */
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useGetJobId, useGetJobMy, useGetReviewMy } from '@warsha/api';
import { AppButton, Card, ErrorView, InfoRow, LoadingView, QueryList, Screen, SectionHeader, StatusBadge, Text } from '@/components/ui';
import { useTheme } from '@/theme/ThemeProvider';
import { formatDate, timeAgo } from './shared';

const dateTime = (iso?: string | null) => (iso ? `${formatDate(iso)} ${new Date(iso).toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' })}` : undefined);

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
        empty={{ icon: 'build', message: t('noJobs') }}
        renderItem={({ item: j }) => (
          <Card onPress={() => router.push({ pathname: '/customer/jobs/[id]', params: { id: j.id! } })}>
            <View className="flex-row items-center justify-between" style={{ gap: 8 }}>
              <Text weight={700} style={{ flex: 1 }}>
                {j.vehicleInfo ?? t('vehicle')}
              </Text>
              <StatusBadge status={j.status ?? ''} />
            </View>
            <Text style={{ color: colors.textMuted, marginTop: 4 }}>{formatDate(j.createdAt)}</Text>
          </Card>
        )}
      />
    </Screen>
  );
}

export function JobDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const job = useGetJobId(id);
  const myReviews = useGetReviewMy();

  if (job.isPending) return <Screen title={t('jobDetails')}><LoadingView /></Screen>;
  if (job.isError) return <Screen title={t('jobDetails')}><ErrorView error={job.error} onRetry={() => void job.refetch()} /></Screen>;
  const j = job.data;
  const reviewed = (myReviews.data ?? []).some((r) => r.bookingId === j.bookingId);
  const canReview = j.status === 'COMPLETED' && !!j.bookingId && !reviewed;

  return (
    <Screen title={t('jobDetails')}>
      <ScrollView contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}>
        <Card>
          <View className="flex-row items-center justify-between" style={{ gap: 8 }}>
            <Text variant="titleMedium" weight={700} style={{ flex: 1 }}>
              {j.vehicleInfo ?? t('vehicle')}
            </Text>
            <StatusBadge status={j.status ?? ''} />
          </View>
          <InfoRow icon="play-arrow" label={t('startedLabel')} value={dateTime(j.startedAt) ?? t('pending')} />
          <InfoRow icon="check-circle" label={t('completed')} value={dateTime(j.completedAt) ?? '—'} />
        </Card>
        {(j.notes ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('notesLabel')} />
            {j.notes!.map((n) => (
              <Card key={n.id}>
                <Text>{n.content}</Text>
                <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 4 }}>{timeAgo(n.createdAt)}</Text>
              </Card>
            ))}
          </>
        ) : null}
        {canReview ? (
          // Flutter opened this without the booking id, so the review always failed.
          <AppButton icon="star" text={t('writeAReview')} onPress={() => router.push({ pathname: '/customer/reviews/write', params: { bookingId: j.bookingId! } })} />
        ) : null}
      </ScrollView>
    </Screen>
  );
}
