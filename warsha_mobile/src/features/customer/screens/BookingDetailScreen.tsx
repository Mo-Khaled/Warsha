/**
 * Booking detail, also shown right after booking: a status hero ("request
 * sent" while pending), a details card (reference, status, workshop, vehicle,
 * when, service, notes) and home / cancel in the floating bottom bar.
 * Logic is the port of booking_confirmation_screen.dart.
 */
import type { ReactNode } from 'react';
import { View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { postBookingIdCancel, useGetBookingId, useGetJobMy, useGetReviewMy } from '@warsha/api';
import {
  AppButton,
  BottomActionBar,
  Card,
  Divider,
  ErrorView,
  Icon,
  LoadingView,
  PressScale,
  Screen,
  StatusChip,
  Text,
  toast,
  useStatusLabel,
} from '@/components/ui';
import { CaretRight, Check, CheckCircle, FlagCheckered, Prohibit, Star, Wrench, X, type PhosphorIcon } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { withAlpha } from '@/theme/color';
import { useTheme } from '@/theme/ThemeProvider';
import { canCancelBooking, canReviewBooking } from '../logic/bookings';
import { confirmCancelBooking, formatBookingWhen } from './shared';

export function BookingDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const booking = useGetBookingId(id);
  // The job the workshop opened for this booking (progress, invoice) and whether it was reviewed.
  const jobs = useGetJobMy();
  const myReviews = useGetReviewMy();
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
  const status = (b.status ?? '').toUpperCase();
  const job = (jobs.data ?? []).find((j) => j.bookingId === b.id);
  const canReview = canReviewBooking(b, job) && !(myReviews.data ?? []).some((r) => r.bookingId === b.id);
  const openJob = job?.id ? () => router.push({ pathname: '/customer/jobs/[id]', params: { id: job.id! } }) : undefined;
  const openWorkshop = b.workshopId ? () => router.push({ pathname: '/customer/workshops/[id]', params: { id: b.workshopId! } }) : undefined;

  return (
    <Screen
      title={t('bookingDetails')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          {canReview ? (
            <AppButton icon={Star} text={t('writeAReview')} onPress={() => router.push({ pathname: '/customer/reviews/write', params: { bookingId: b.id! } })} />
          ) : null}
          {openJob ? <AppButton variant={canReview ? 'neutral' : 'primary'} icon={Wrench} text={t('jobDetails')} onPress={openJob} /> : null}
          {!openJob && !canReview ? <AppButton text={t('backToHome')} onPress={() => router.dismissTo('/customer')} /> : null}
          {canCancelBooking(b, job) ? (
            <AppButton variant="destructive" text={t('cancel')} loading={cancel.isPending} onPress={() => confirmCancelBooking(t, () => cancel.mutate())} />
          ) : null}
        </BottomActionBar>
      }
    >
      <View style={{ gap: 24 }}>
        <StatusHero status={status} />

        <Card padding={0}>
          <View className="flex-row items-center" style={{ gap: 12, paddingHorizontal: 16, paddingTop: 16, paddingBottom: 6 }}>
            <Text style={{ flex: 1, fontSize: 13, color: colors.textTertiary }} numberOfLines={1}>
              {/* LTR isolate: a Latin reference inside Arabic text. */}
              {b.id ? `⁦#${b.id.slice(0, 8).toUpperCase()}⁩` : ''}
            </Text>
            {status ? <StatusChip status={status} size="small" /> : null}
          </View>
          <DetailRow label={t('workshop')} value={b.workshopName ?? t('workshopFallbackTitle')} onPress={openWorkshop} accessibilityHint={t('goToWorkshop')} first />
          <DetailRow label={t('vehicle')} value={b.vehicleInfo} />
          <DetailRow label={t('date')} value={formatBookingWhen(b, t)} />
          <DetailRow label={t('service')} value={b.serviceName ? localizeServiceName(b.serviceName) : null} />
          <DetailRow label={t('notes')} value={b.notes} />
        </Card>
      </View>
    </Screen>
  );
}

const HERO: Record<string, { icon: PhosphorIcon; tone: 'primary' | 'success' | 'error' | 'neutral' }> = {
  PENDING: { icon: Check, tone: 'primary' },
  CONFIRMED: { icon: CheckCircle, tone: 'success' },
  IN_PROGRESS: { icon: Wrench, tone: 'neutral' },
  COMPLETED: { icon: FlagCheckered, tone: 'success' },
  CANCELLED: { icon: X, tone: 'error' },
  REJECTED: { icon: Prohibit, tone: 'error' },
};

/** Big status mark and title; while pending it reads as "request sent". */
function StatusHero({ status }: { status: string }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const statusLabel = useStatusLabel();
  const hero = HERO[status] ?? { icon: Check, tone: 'neutral' as const };
  const pending = status === 'PENDING';
  const bg = {
    primary: colors.primary,
    success: withAlpha(colors.success, 0.15),
    error: withAlpha(colors.error, 0.12),
    neutral: colors.cardHighlight,
  }[hero.tone];
  const fg = { primary: colors.onPrimary, success: colors.success, error: colors.error, neutral: colors.textPrimary }[hero.tone];
  return (
    <View style={{ alignItems: 'center', gap: 10, paddingTop: 12 }}>
      <View style={{ width: 76, height: 76, borderRadius: 38, backgroundColor: bg, alignItems: 'center', justifyContent: 'center', marginBottom: 6 }}>
        <Icon icon={hero.icon} size={38} weight="bold" color={fg} />
      </View>
      <Text variant="title" accessibilityRole="header" style={{ textAlign: 'center' }}>
        {pending ? t('bookingSentTitle') : statusLabel(status)}
      </Text>
      {pending ? <Text style={{ color: colors.textSecondary, fontSize: 16, lineHeight: 23, textAlign: 'center' }}>{t('bookingSentBody')}</Text> : null}
    </View>
  );
}

function DetailRow({
  label,
  value,
  onPress,
  accessibilityHint,
  first,
}: {
  label: string;
  value?: string | null;
  onPress?: () => void;
  accessibilityHint?: string;
  first?: boolean;
}) {
  const { colors } = useTheme();
  if (!value) return null;
  const content: ReactNode = (
    <View className="flex-row items-center" style={{ gap: 12, paddingVertical: 14 }}>
      <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{label}</Text>
      <Text weight={600} style={{ flex: 1, fontSize: 16, textAlign: 'right' }} numberOfLines={2}>
        {value}
      </Text>
      {onPress ? <Icon icon={CaretRight} size={16} directional color={colors.textTertiary} /> : null}
    </View>
  );
  return (
    <View style={{ paddingHorizontal: 16 }}>
      {first ? null : <Divider />}
      {onPress ? (
        <PressScale haptic={false} onPress={onPress} accessibilityRole="button" accessibilityLabel={`${label}: ${value}`} accessibilityHint={accessibilityHint}>
          {content}
        </PressScale>
      ) : (
        content
      )}
    </View>
  );
}
