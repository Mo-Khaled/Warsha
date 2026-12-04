/** Port of reviews_reply_screen.dart: the workshop's reviews, with a reply box on unanswered ones. */
import { useState } from 'react';
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { postReviewIdReply, useGetReviewWorkshopWorkshopId, type ReviewDto } from '@warsha/api';
import { ActionButton, AppTextField, Card, ErrorView, LoadingView, PressScale, QueryList, RatingStars, Screen, Text, toast } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { timeAgo } from '@/features/customer/screens/shared';
import { useMyWorkshop } from '../api';

export function ReviewsReplyScreen() {
  const { t } = useTranslation();
  const workshop = useMyWorkshop();
  const id = workshop.data?.id;
  const reviews = useGetReviewWorkshopWorkshopId(id ?? '', { query: { enabled: !!id } });

  if (workshop.isPending) return <Screen title={t('reviews')}><LoadingView /></Screen>;
  if (workshop.isError || !id) {
    return (
      <Screen title={t('reviews')}>
        <ErrorView error={workshop.error} message={workshop.error ? undefined : t('noWorkshopYet')} onRetry={() => void workshop.refetch()} />
      </Screen>
    );
  }
  return (
    <Screen title={t('reviews')}>
      <QueryList
        query={reviews}
        data={reviews.data}
        keyExtractor={(r) => r.id!}
        empty={{ icon: 'star-outline', message: t('noReviews') }}
        renderItem={({ item }) => <ReviewCard review={item} />}
      />
    </Screen>
  );
}

function ReviewCard({ review }: { review: ReviewDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [open, setOpen] = useState(false);
  const [text, setText] = useState('');
  const reply = useMutation({
    mutationFn: (content: string) => postReviewIdReply(review.id!, { content }),
    onSuccess: () => {
      setOpen(false);
      setText('');
      toast.success(t('replySent'));
      void refresh('reviews');
    },
    onError: (e) => toast.error(errorMessage(e, t)),
  });
  const send = () => {
    const content = text.trim();
    if (content) reply.mutate(content);
  };

  return (
    <Card>
      <View className="flex-row items-start" style={{ gap: 12 }}>
        <View style={{ flex: 1, gap: 4 }}>
          <Text weight={700}>{review.customerName ?? t('customer')}</Text>
          <RatingStars rating={review.rating ?? 0} size={14} />
        </View>
        <Text style={{ color: colors.textTertiary, fontSize: 12 }}>{timeAgo(review.createdAt)}</Text>
      </View>
      {review.comment ? <Text style={{ color: colors.textSecondary, marginTop: 10 }}>{review.comment}</Text> : null}

      {review.reply ? (
        <View style={{ marginTop: 12, padding: 12, borderRadius: 12, backgroundColor: colors.cardHighlight, gap: 4 }}>
          <Text weight={700} style={{ color: colors.primary, fontSize: 12 }}>
            {t('yourReply')}
          </Text>
          <Text>{review.reply.content}</Text>
        </View>
      ) : open ? (
        <View style={{ marginTop: 12, gap: 10 }}>
          <AppTextField value={text} onChangeText={setText} placeholder={t('writeYourReply')} multiline autoFocus />
          <View className="flex-row items-center" style={{ gap: 12 }}>
            <PressScale onPress={() => setOpen(false)} accessibilityRole="button" style={{ padding: 8 }}>
              <Text style={{ color: colors.textMuted }}>{t('cancel')}</Text>
            </PressScale>
            <ActionButton label={t('send')} color={colors.primary} disabled={!text.trim() || reply.isPending} onPress={send} />
          </View>
        </View>
      ) : (
        <View style={{ marginTop: 12, alignSelf: 'flex-end', width: 140 }}>
          <ActionButton label={t('reply')} color={colors.primary} onPress={() => setOpen(true)} />
        </View>
      )}
    </Card>
  );
}
