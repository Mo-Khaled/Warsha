/**
 * Reviews: the workshop's average and count up top, then one card per
 * review (customer, stars, time, comment). Answered reviews show the reply in
 * a tinted block; unanswered ones get a reply button that opens the field in
 * place. Logic is the port of reviews_reply_screen.dart.
 */
import { useState } from 'react';
import { View } from 'react-native';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { postReviewIdReply, useGetReviewWorkshopWorkshopId, type ReviewDto, type WorkshopDto } from '@warsha/api';
import { AppButton, AppTextField, Card, ErrorView, Icon, LoadingView, QueryList, RatingStars, Screen, Text, toast, UserAvatar } from '@/components/ui';
import { ChatCircle, Star } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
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
        contentPadding={20}
        itemGap={12}
        header={reviews.data?.length && workshop.data ? <Summary workshop={workshop.data} /> : undefined}
        empty={{ icon: Star, message: t('noReviews') }}
        renderItem={({ item }) => <ReviewCard review={item} />}
      />
    </Screen>
  );
}

function Summary({ workshop: w }: { workshop: WorkshopDto }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const rating = w.ratingAverage ?? 0;
  return (
    <View className="flex-row items-center" style={{ gap: 14, marginBottom: 16, paddingHorizontal: 4 }}>
      <Text weight={700} style={{ fontSize: 44, lineHeight: 52 }}>
        {localizeDigits(rating.toFixed(1))}
      </Text>
      <View style={{ gap: 4 }}>
        <RatingStars rating={rating} size={18} />
        <Text style={{ color: colors.textSecondary, fontSize: 14 }}>{localizeDigits(t('reviewsCount', { count: w.reviewCount ?? 0 }))}</Text>
      </View>
    </View>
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
  const name = review.customerName ?? t('customer');

  return (
    <Card>
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <UserAvatar name={name} size={40} />
        <View style={{ flex: 1, gap: 3 }}>
          <Text weight={700} style={{ fontSize: 16 }} numberOfLines={1}>
            {name}
          </Text>
          <RatingStars rating={review.rating ?? 0} size={14} />
        </View>
        <Text style={{ color: colors.textTertiary, fontSize: 13, alignSelf: 'flex-start' }}>{timeAgo(review.createdAt)}</Text>
      </View>
      {review.comment ? <Text style={{ fontSize: 15, lineHeight: 22, marginTop: 12 }}>{review.comment}</Text> : null}

      {review.reply ? (
        <View style={{ marginTop: 12, padding: 12, borderRadius: 14, backgroundColor: colors.cardHighlight, gap: 4 }}>
          <View className="flex-row items-center" style={{ gap: 6 }}>
            <Icon icon={ChatCircle} size={14} color={colors.textSecondary} weight="fill" />
            <Text weight={600} style={{ color: colors.textSecondary, fontSize: 13 }}>
              {t('yourReply')}
            </Text>
          </View>
          <Text style={{ fontSize: 15, lineHeight: 21 }}>{review.reply.content}</Text>
        </View>
      ) : open ? (
        <View style={{ marginTop: 12, gap: 10 }}>
          <AppTextField value={text} onChangeText={setText} placeholder={t('writeYourReply')} multiline autoFocus />
          <View className="flex-row" style={{ gap: 10 }}>
            <View style={{ flex: 1 }}>
              <AppButton variant="neutral" size="small" text={t('cancel')} onPress={() => setOpen(false)} />
            </View>
            <View style={{ flex: 1 }}>
              <AppButton size="small" text={t('send')} loading={reply.isPending} disabled={!text.trim()} onPress={send} />
            </View>
          </View>
        </View>
      ) : (
        <View style={{ marginTop: 12, alignSelf: 'flex-start' }}>
          <AppButton variant="neutral" size="small" icon={ChatCircle} text={t('reply')} onPress={() => setOpen(true)} />
        </View>
      )}
    </Card>
  );
}
