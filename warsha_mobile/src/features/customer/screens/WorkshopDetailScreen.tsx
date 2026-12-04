/**
 * Port of workshop_detail_screen.dart: photos, rating, contact, directions,
 * services, branches, working hours, promotions, reviews, favourite, book.
 */
import { Linking, ScrollView, Share, View } from 'react-native';
import { useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { Image } from 'expo-image';
import { MaterialIcons } from '@expo/vector-icons';
import {
  deleteFavoriteWorkshopWorkshopId,
  postFavoriteWorkshopWorkshopId,
  useGetAnnouncement,
  useGetReviewWorkshopWorkshopId,
  useGetWorkshopId,
} from '@warsha/api';
import {
  AppButton,
  Card,
  ErrorView,
  InfoRow,
  LoadingView,
  PressScale,
  RatingStars,
  Screen,
  SectionHeader,
  Text,
  toast,
} from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { useFavoriteIds } from '../api';
import { directionsUrl, workshopAddress } from '../logic/workshops';
import { startBooking } from './bookingLaunch';
import { formatDate, formatTime } from './shared';

const DAY_KEYS = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'] as const;
const REVIEWS_SHOWN = 3;

export function WorkshopDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors } = useTheme();
  const workshop = useGetWorkshopId(id);
  const reviews = useGetReviewWorkshopWorkshopId(id);
  const promotions = useGetAnnouncement({ type: 'PROMOTION', workshopId: id });
  const favoriteIds = useFavoriteIds();
  const isFavorite = favoriteIds.has(id);

  const favorite = useMutation({
    mutationFn: async () => {
      await (isFavorite ? deleteFavoriteWorkshopWorkshopId(id) : postFavoriteWorkshopWorkshopId(id));
    },
    onSuccess: () => void refresh('favorites'),
    onError: (e) => toast.error(errorMessage(e, t)),
  });

  if (workshop.isPending) return <Screen title={t('workshopFallbackTitle')}><LoadingView /></Screen>;
  if (workshop.isError) return <Screen title={t('workshopFallbackTitle')}><ErrorView error={workshop.error} onRetry={() => void workshop.refetch()} /></Screen>;
  const w = workshop.data;
  const phone = w.phoneNumbers?.find((p) => p.number)?.number ?? w.branches?.find((b) => b.phoneNumber)?.phoneNumber;
  const maps = directionsUrl(w);
  const reviewList = reviews.data ?? [];

  const call = () => void Linking.openURL(`tel:${phone}`).catch(() => toast.error(t('unableToPlaceCall')));
  const share = () => void Share.share({ message: `${t('shareWorkshopIntro')}\n${w.name}\nhttps://warshaeg.app` }).catch(() => undefined);

  return (
    <Screen
      title={w.name ?? t('workshopFallbackTitle')}
      actions={
        <>
          <PressScale onPress={share} accessibilityLabel={t('shareWorkshopIntro')} style={{ padding: 10 }}>
            <MaterialIcons name="share" size={22} color={colors.textPrimary} />
          </PressScale>
          <PressScale onPress={() => favorite.mutate()} accessibilityLabel={t('filterFavoritesOnly')} accessibilityState={{ selected: isFavorite }} style={{ padding: 10 }}>
            <MaterialIcons name={isFavorite ? 'favorite' : 'favorite-border'} size={22} color={isFavorite ? colors.error : colors.textPrimary} />
          </PressScale>
        </>
      }
    >
      <ScrollView contentContainerStyle={{ padding: 16, gap: 12, paddingBottom: 40 }}>
        {(w.photos ?? []).length > 0 ? (
          <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 8 }}>
            {w.photos!.map((uri) => (
              <Image key={uri} source={{ uri }} style={{ width: 260, height: 160, borderRadius: 12 }} contentFit="cover" />
            ))}
          </ScrollView>
        ) : null}

        <Card>
          <View className="flex-row items-center" style={{ gap: 8 }}>
            <RatingStars rating={w.ratingAverage ?? 0} />
            <Text style={{ color: colors.textMuted }}>
              {t('ratingReviewsSummary', { rating: localizeDigits((w.ratingAverage ?? 0).toFixed(1)), count: w.reviewCount ?? 0 })}
            </Text>
          </View>
          <Text weight={700} style={{ marginTop: 8, color: w.isOpen ? colors.success : colors.error }}>
            {w.isOpen ? t('workshopCurrentlyOpen') : t('workshopCurrentlyClosed')}
          </Text>
          {w.description ? <Text style={{ color: colors.textSecondary, marginTop: 8 }}>{w.description}</Text> : null}
          <InfoRow icon="place" label={t('address')} value={workshopAddress(w)} />
          <View className="flex-row" style={{ gap: 12, marginTop: 8 }}>
            {phone ? (
              <View style={{ flex: 1 }}>
                <AppButton outlined icon="call" text={t('callLabel')} onPress={call} />
              </View>
            ) : null}
            {maps ? (
              <View style={{ flex: 1 }}>
                <AppButton outlined icon="directions" text={t('directionsLabel')} onPress={() => void Linking.openURL(maps).catch(() => undefined)} />
              </View>
            ) : null}
          </View>
        </Card>

        <AppButton icon="event" text={t('bookNow')} onPress={() => void startBooking(id)} />

        {(w.services ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('services')} />
            <Card>
              {w.services!.map((s) => (
                <Text key={s} style={{ paddingVertical: 4 }}>
                  • {localizeServiceName(s)}
                </Text>
              ))}
            </Card>
          </>
        ) : null}

        {(w.branches ?? []).filter((b) => b.isActive).length > 0 ? (
          <>
            <SectionHeader label={t('branchesLabel')} />
            {w.branches!
              .filter((b) => b.isActive)
              .map((b) => (
                <Card key={b.id}>
                  <Text weight={700}>{b.name}</Text>
                  <Text style={{ color: colors.textMuted, marginTop: 2 }}>{workshopAddress(b)}</Text>
                  {b.phoneNumber ? (
                    <Text style={{ color: colors.primary, marginTop: 4 }} onPress={() => void Linking.openURL(`tel:${b.phoneNumber}`)}>
                      {b.phoneNumber}
                    </Text>
                  ) : null}
                </Card>
              ))}
          </>
        ) : null}

        {(w.workingHours ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('workingHours')} />
            <Card>
              {[...w.workingHours!]
                .sort((a, b) => (a.dayOfWeek ?? 0) - (b.dayOfWeek ?? 0))
                .map((h) => (
                  <View key={h.dayOfWeek} className="flex-row justify-between" style={{ paddingVertical: 4 }}>
                    <Text>{t(DAY_KEYS[h.dayOfWeek ?? 0] ?? 'sunday')}</Text>
                    <Text style={{ color: h.isClosed ? colors.error : colors.textSecondary }}>
                      {h.isClosed ? t('dayClosed') : `${formatTime(h.openTime)} – ${formatTime(h.closeTime)}`}
                    </Text>
                  </View>
                ))}
            </Card>
          </>
        ) : null}

        {(promotions.data ?? []).length > 0 ? (
          <>
            <SectionHeader label={t('dashboardPromotionsLabel')} />
            {promotions.data!.map((p) => (
              <Card key={p.id}>
                <Text weight={700}>{p.title}</Text>
                {p.body ? <Text style={{ color: colors.textMuted, marginTop: 4 }}>{p.body}</Text> : null}
                {p.validUntil ? (
                  <Text style={{ color: colors.textTertiary, fontSize: 12, marginTop: 4 }}>{t('validUntilDate', { date: formatDate(p.validUntil) })}</Text>
                ) : null}
              </Card>
            ))}
          </>
        ) : null}

        <SectionHeader label={t('reviewsLabel')} />
        {reviewList.length === 0 ? (
          <Text style={{ color: colors.textMuted }}>{t('noReviewsYet')}</Text>
        ) : (
          <>
            {reviewList.slice(0, REVIEWS_SHOWN).map((r) => (
              <Card key={r.id}>
                <View className="flex-row items-center justify-between">
                  <Text weight={700}>{r.customerName ?? t('customerFallback')}</Text>
                  <RatingStars rating={r.rating ?? 0} size={14} />
                </View>
                {r.comment ? <Text style={{ color: colors.textSecondary, marginTop: 6 }}>{r.comment}</Text> : null}
                {r.reply?.content ? (
                  <Text style={{ color: colors.textMuted, marginTop: 6, fontStyle: 'italic' }}>
                    {t('workshopReplyLabel')}: {r.reply.content}
                  </Text>
                ) : null}
              </Card>
            ))}
            {reviewList.length > REVIEWS_SHOWN ? (
              <Text style={{ color: colors.textMuted }}>{t('andMoreReviews', { count: reviewList.length - REVIEWS_SHOWN })}</Text>
            ) : null}
          </>
        )}
      </ScrollView>
    </Screen>
  );
}
