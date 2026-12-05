/**
 * Write a review: the workshop's round photo, name and what was done (from
 * the booking), large tappable stars with the rating word under them, the
 * comment field, and submit in the floating bottom bar. Logic is the port of
 * write_review_screen.dart and ValidateReviewUseCase.
 */
import { useState } from 'react';
import { View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { postReview, useGetBookingId, useGetWorkshopId } from '@warsha/api';
import { AppButton, AppTextField, BottomActionBar, RatingInput, Screen, Text, toast, WorkshopAvatar } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { validateReview } from '../logic/bookings';
import { formatBookingWhen } from './shared';

const RATING_LABELS = ['', 'ratingPoor', 'ratingFair', 'ratingGood', 'ratingVeryGood', 'ratingExcellent'];

export function WriteReviewScreen() {
  const { bookingId } = useLocalSearchParams<{ bookingId?: string }>();
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const [rating, setRating] = useState(0);
  const [comment, setComment] = useState('');
  // Display only: who and what is being reviewed. The screen works without them.
  const booking = useGetBookingId(bookingId ?? '', { query: { enabled: !!bookingId } });
  const workshopId = booking.data?.workshopId;
  const workshop = useGetWorkshopId(workshopId ?? '', { query: { enabled: !!workshopId } });

  const submit = useMutation({
    mutationFn: () => postReview({ bookingId: bookingId!, rating, comment: comment.trim() || null }),
    onSuccess: () => {
      toast.success(t('reviewSubmitted'));
      void refresh('reviews', 'jobs');
      router.back();
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  const onSubmit = () => {
    if (!bookingId) return toast.error(t('missingBookingId'));
    const err = validateReview(rating, comment);
    if (err) return toast.error(t(err));
    submit.mutate();
  };

  const b = booking.data;
  const name = b?.workshopName || workshop.data?.name;
  const parts = b ? [b.serviceName ? localizeServiceName(b.serviceName) : null, formatBookingWhen(b, t)].filter(Boolean) : [];
  // Each part in its own isolate so a Latin service name keeps the line in Arabic (RTL) order.
  const details = i18n.language === 'ar' ? `\u200F${parts.map((d) => `\u2068${d}\u2069`).join(' · ')}` : parts.join(' · ');

  return (
    <Screen
      title={t('writeAReview')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton text={t('submitReview')} loading={submit.isPending} disabled={rating === 0} onPress={onSubmit} />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 28 }}>
        <View style={{ alignItems: 'center', gap: 4, paddingTop: 4 }}>
          {name ? (
            <>
              <WorkshopAvatar name={name} photos={workshop.data?.photos} size={72} radius={36} />
              <Text variant="title2" weight={700} style={{ textAlign: 'center', marginTop: 10 }} numberOfLines={2}>
                {name}
              </Text>
              {parts.length ? (
                <Text style={{ color: colors.textSecondary, fontSize: 15, textAlign: 'center' }} numberOfLines={2}>
                  {details}
                </Text>
              ) : null}
            </>
          ) : (
            <Text variant="title2" weight={700} style={{ textAlign: 'center' }}>
              {t('howWasYourExperience')}
            </Text>
          )}
        </View>

        <View style={{ alignItems: 'center', gap: 10 }}>
          <RatingInput value={rating} onChange={setRating} size={44} />
          <Text variant="headline" style={{ textAlign: 'center', color: rating ? colors.textPrimary : colors.textSecondary }}>
            {rating ? t(RATING_LABELS[rating]!) : t('tapToRate')}
          </Text>
        </View>

        <AppTextField label={t('commentOptional')} placeholder={t('tellUsAboutExperience')} value={comment} onChangeText={setComment} multiline />
      </View>
    </Screen>
  );
}
