/** Port of write_review_screen.dart and ValidateReviewUseCase. */
import { useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import { postReview } from '@warsha/api';
import { AppButton, AppTextField, PressScale, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { haptics } from '@/lib/haptics';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { validateReview } from '../logic/bookings';

const RATING_LABELS = ['', 'ratingPoor', 'ratingFair', 'ratingGood', 'ratingVeryGood', 'ratingExcellent'];

export function WriteReviewScreen() {
  const { bookingId } = useLocalSearchParams<{ bookingId?: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [rating, setRating] = useState(0);
  const [comment, setComment] = useState('');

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

  return (
    <Screen title={t('writeAReview')}>
      <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={{ padding: 24, gap: 16 }}>
        <Text variant="titleMedium" weight={700} style={{ textAlign: 'center' }}>
          {t('howWasYourExperience')}
        </Text>
        <View className="flex-row justify-center" style={{ gap: 4 }} accessibilityRole="adjustable" accessibilityValue={{ min: 0, max: 5, now: rating }}>
          {[1, 2, 3, 4, 5].map((n) => (
            <PressScale
              key={n}
              onPress={() => {
                haptics.selection();
                setRating(n);
              }}
              accessibilityLabel={`${n}`}
              style={{ padding: 4 }}
            >
              <MaterialIcons name={n <= rating ? 'star' : 'star-border'} size={40} color={colors.warning} />
            </PressScale>
          ))}
        </View>
        <Text style={{ textAlign: 'center', color: colors.textMuted }}>{rating ? t(RATING_LABELS[rating]!) : t('tapToRate')}</Text>
        <AppTextField label={t('commentOptional')} placeholder={t('tellUsAboutExperience')} value={comment} onChangeText={setComment} multiline />
        <AppButton text={t('submitReview')} loading={submit.isPending} disabled={rating === 0} onPress={onSubmit} />
      </ScrollView>
    </Screen>
  );
}
