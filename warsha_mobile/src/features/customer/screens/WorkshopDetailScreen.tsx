/**
 * Workshop detail: a photo carousel with round back / share / favourite
 * buttons over it, the name and a rating · distance · open line, contact and
 * promotions, then pill tabs (services, branches, hours, reviews) and the book
 * button fixed at the bottom. Logic is the port of workshop_detail_screen.dart.
 */
import { useState, type ReactNode } from 'react';
import { Linking, ScrollView, Share, useWindowDimensions, View } from 'react-native';
import { useLocalSearchParams } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation } from '@tanstack/react-query';
import { Image } from 'expo-image';
import {
  deleteFavoriteWorkshopWorkshopId,
  postFavoriteWorkshopWorkshopId,
  useGetAnnouncement,
  useGetReviewWorkshopWorkshopId,
  useGetWorkshopId,
  type WorkshopDto,
} from '@warsha/api';
import {
  AppButton,
  BackButton,
  BottomActionBar,
  Card,
  Divider,
  ErrorView,
  FilterPill,
  FilterRow,
  Icon,
  IconTile,
  LoadingView,
  PressScale,
  RatingStars,
  RoundButton,
  Screen,
  Text,
  toast,
} from '@/components/ui';
import { CalendarCheck, Camera, Heart, Lock, MapPin, NavigationArrow, Phone, ShareNetwork, Star, Tag, Wrench } from '@/components/ui/icons';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { localizeServiceName } from '@/lib/lookupLocalizations';
import { refresh } from '@/lib/refresh';
import { useTheme } from '@/theme/ThemeProvider';
import { categoryColors } from '@/theme/tokens';
import { useFavoriteIds, useServiceCatalog } from '../api';
import { categoryStyle } from '../components/categoryStyle';
import { directionsUrl, workshopAddress } from '../logic/workshops';
import { startBooking } from './bookingLaunch';
import { formatDate, formatTime } from './shared';

/** The API's week runs Monday (0) to Sunday (6). */
const DAY_KEYS = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'] as const;
const REVIEWS_SHOWN = 3;
const HERO_MARGIN = 12;

type Tab = 'services' | 'branches' | 'hours' | 'reviews';

export function WorkshopDetailScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { t } = useTranslation();
  const { colors, scheme } = useTheme();
  const workshop = useGetWorkshopId(id);
  const reviews = useGetReviewWorkshopWorkshopId(id);
  const promotions = useGetAnnouncement({ type: 'PROMOTION', workshopId: id });
  const { services: catalog } = useServiceCatalog();
  const favoriteIds = useFavoriteIds();
  const isFavorite = favoriteIds.has(id);
  const [tab, setTab] = useState<Tab | null>(null);
  const [allReviews, setAllReviews] = useState(false);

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
  const branches = (w.branches ?? []).filter((b) => b.isActive);
  const hours = [...(w.workingHours ?? [])].sort((a, b) => (a.dayOfWeek ?? 0) - (b.dayOfWeek ?? 0));
  const address = workshopAddress(w);

  // Services with their category (for the coloured icon) when the catalogue knows them.
  const serviceRows = (w.services ?? []).map((name, i) => {
    const byId = w.serviceIds?.[i] ? catalog.find((s) => s.id === w.serviceIds![i]) : undefined;
    const match = byId?.name === name ? byId : catalog.find((s) => s.name === name);
    return { name, category: match?.categoryName };
  });

  const tabs: [Tab, string][] = [
    ...(serviceRows.length ? [['services', t('services')] as [Tab, string]] : []),
    ...(branches.length ? [['branches', t('branchesLabel')] as [Tab, string]] : []),
    ...(hours.length ? [['hours', t('workingHours')] as [Tab, string]] : []),
    ['reviews', t('reviews')],
  ];
  const active = tab && tabs.some(([k]) => k === tab) ? tab : tabs[0]![0];

  const call = () => void Linking.openURL(`tel:${phone}`).catch(() => toast.error(t('unableToPlaceCall')));
  const share = () => void Share.share({ message: `${t('shareWorkshopIntro')}\n${w.name}\nhttps://warshaeg.app` }).catch(() => undefined);

  return (
    <Screen
      showBack={false}
      scroll
      footer={
        <BottomActionBar>
          <AppButton icon={CalendarCheck} text={t('bookNow')} onPress={() => void startBooking(id)} />
        </BottomActionBar>
      }
    >
      <Hero
        workshop={w}
        actions={
          <>
            <RoundButton icon={ShareNetwork} onPress={share} accessibilityLabel={t('shareWorkshopIntro')} />
            <PressHeart active={isFavorite} onPress={() => !favorite.isPending && favorite.mutate()} label={t('filterFavoritesOnly')} />
          </>
        }
      />

      <View style={{ paddingHorizontal: 20, paddingTop: 18, gap: 18 }}>
        <View style={{ gap: 6 }}>
          <Text variant="title" accessibilityRole="header">
            {w.name ?? t('workshopFallbackTitle')}
          </Text>
          <View className="flex-row items-center flex-wrap" style={{ columnGap: 12, rowGap: 4 }}>
            <View className="flex-row items-center" style={{ gap: 4 }}>
              <Icon icon={Star} size={16} weight="fill" color={colors.textPrimary} />
              <Text weight={600} style={{ fontSize: 15 }}>
                {localizeDigits((w.ratingAverage ?? 0).toFixed(1))}
              </Text>
              <Text style={{ fontSize: 15, color: colors.textSecondary }}>({localizeDigits(w.reviewCount ?? 0)})</Text>
            </View>
            {w.completedJobsCount ? (
              <View className="flex-row items-center" style={{ gap: 4 }}>
                <Icon icon={Wrench} size={15} weight="fill" color={colors.accent} />
                <Text style={{ fontSize: 15, color: colors.textSecondary }}>{localizeDigits(t('customersViaWarsha', { count: w.completedJobsCount }))}</Text>
              </View>
            ) : null}
            {w.distanceKm != null ? (
              <Text style={{ fontSize: 15, color: colors.textSecondary }}>
                {localizeDigits(w.distanceKm.toFixed(1))} {t('km')}
              </Text>
            ) : null}
            <View className="flex-row items-center" style={{ gap: 6 }}>
              <View style={{ width: 8, height: 8, borderRadius: 4, backgroundColor: w.isOpen ? colors.success : colors.textTertiary }} />
              <Text weight={600} style={{ fontSize: 15, color: w.isOpen ? colors.textPrimary : colors.textSecondary }}>
                {w.isOpen ? t('workshopCurrentlyOpen') : t('workshopCurrentlyClosed')}
              </Text>
            </View>
          </View>
          {w.description ? <Text style={{ color: colors.textSecondary, fontSize: 15, lineHeight: 22, marginTop: 4 }}>{w.description}</Text> : null}
        </View>

        {address || phone || maps || w.contactLocked ? (
          <Card>
            {address ? (
              <View className="flex-row items-center" style={{ gap: 12 }}>
                <IconTile icon={MapPin} />
                <Text style={{ flex: 1, fontSize: 15, lineHeight: 21 }}>{address}</Text>
              </View>
            ) : null}
            {!phone && w.contactLocked ? (
              <View className="flex-row items-center" style={{ gap: 12, marginTop: address ? 14 : 0 }}>
                <IconTile icon={Lock} />
                <Text style={{ flex: 1, fontSize: 14, lineHeight: 20, color: colors.textSecondary }}>{t('contactAfterBooking')}</Text>
              </View>
            ) : null}
            {phone || maps ? (
              <View className="flex-row" style={{ gap: 10, marginTop: address || w.contactLocked ? 14 : 0 }}>
                {phone ? (
                  <View style={{ flex: 1 }}>
                    <AppButton variant="neutral" size="small" icon={Phone} text={t('callLabel')} onPress={call} />
                  </View>
                ) : null}
                {maps ? (
                  <View style={{ flex: 1 }}>
                    <AppButton variant="neutral" size="small" icon={NavigationArrow} text={t('directionsLabel')} onPress={() => void Linking.openURL(maps).catch(() => undefined)} />
                  </View>
                ) : null}
              </View>
            ) : null}
          </Card>
        ) : null}

        {(promotions.data ?? []).map((p) => (
          <Card key={p.id}>
            <View className="flex-row" style={{ gap: 12 }}>
              <IconTile icon={Tag} color={categoryColors[scheme].brakes} />
              <View style={{ flex: 1 }}>
                <Text variant="headline">{p.title}</Text>
                {p.body ? <Text style={{ color: colors.textSecondary, fontSize: 15, marginTop: 2 }}>{p.body}</Text> : null}
                {p.validUntil ? (
                  <Text style={{ color: colors.textTertiary, fontSize: 13, marginTop: 4 }}>{t('validUntilDate', { date: formatDate(p.validUntil) })}</Text>
                ) : null}
              </View>
            </View>
          </Card>
        ))}

        <View style={{ gap: 12 }}>
          <FilterRow>
            {tabs.map(([key, label]) => (
              <FilterPill key={key} label={label} selected={key === active} onPress={() => setTab(key)} />
            ))}
          </FilterRow>

          {active === 'services' ? (
            <Group>
              {serviceRows.map((s) => {
                const style = categoryStyle(s.category, scheme);
                return (
                  <Row key={s.name}>
                    <IconTile icon={style.icon} color={style.color} />
                    <Text variant="headline" style={{ flex: 1 }}>
                      {localizeServiceName(s.name)}
                    </Text>
                  </Row>
                );
              })}
            </Group>
          ) : null}

          {active === 'branches' ? (
            <Group>
              {branches.map((b) => (
                <Row key={b.id}>
                  <IconTile icon={MapPin} />
                  <View style={{ flex: 1 }}>
                    <Text variant="headline">{b.name}</Text>
                    {workshopAddress(b) ? <Text style={{ color: colors.textSecondary, fontSize: 14, marginTop: 2 }}>{workshopAddress(b)}</Text> : null}
                  </View>
                  {b.phoneNumber ? (
                    <RoundButton icon={Phone} onPress={() => void Linking.openURL(`tel:${b.phoneNumber}`)} accessibilityLabel={`${t('callLabel')} ${b.phoneNumber}`} />
                  ) : null}
                </Row>
              ))}
            </Group>
          ) : null}

          {active === 'hours' ? (
            <Group>
              {hours.map((h) => (
                <Row key={h.dayOfWeek} compact>
                  <Text weight={500} style={{ flex: 1, fontSize: 16 }}>
                    {t(DAY_KEYS[h.dayOfWeek ?? 0] ?? 'sunday')}
                  </Text>
                  <Text style={{ fontSize: 15, color: h.isClosed ? colors.error : colors.textSecondary }}>
                    {h.isClosed ? t('dayClosed') : `⁦${formatTime(h.openTime)} – ${formatTime(h.closeTime)}⁩`}
                  </Text>
                </Row>
              ))}
            </Group>
          ) : null}

          {active === 'reviews' ? (
            reviewList.length === 0 ? (
              <Text style={{ color: colors.textSecondary, fontSize: 15 }}>{t('noReviewsYet')}</Text>
            ) : (
              <View style={{ gap: 10 }}>
                {(allReviews ? reviewList : reviewList.slice(0, REVIEWS_SHOWN)).map((r) => (
                  <Card key={r.id}>
                    <View className="flex-row items-center" style={{ gap: 8 }}>
                      <Text variant="headline" style={{ flex: 1 }} numberOfLines={1}>
                        {r.customerName ?? t('customerFallback')}
                      </Text>
                      <RatingStars rating={r.rating ?? 0} size={14} />
                    </View>
                    {r.comment ? <Text style={{ color: colors.textSecondary, fontSize: 15, lineHeight: 22, marginTop: 6 }}>{r.comment}</Text> : null}
                    {r.reply?.content ? (
                      <View style={{ marginTop: 10, padding: 12, borderRadius: 14, backgroundColor: colors.cardHighlight }}>
                        <Text weight={600} style={{ fontSize: 13, color: colors.textSecondary }}>
                          {t('workshopReplyLabel')}
                        </Text>
                        <Text style={{ fontSize: 15, marginTop: 2 }}>{r.reply.content}</Text>
                      </View>
                    ) : null}
                  </Card>
                ))}
                {!allReviews && reviewList.length > REVIEWS_SHOWN ? (
                  <PressScale haptic={false} accessibilityRole="button" onPress={() => setAllReviews(true)} style={{ alignSelf: 'flex-start', paddingVertical: 6 }}>
                    <Text weight={600} style={{ fontSize: 15, textDecorationLine: 'underline' }}>
                      {localizeDigits(t('andMoreReviews', { count: reviewList.length - REVIEWS_SHOWN }))}
                    </Text>
                  </PressScale>
                ) : null}
              </View>
            )
          ) : null}
        </View>
      </View>
    </Screen>
  );
}

/** Photos as a paged carousel with a counter, or a plain panel; the top buttons float over it. */
function Hero({ workshop: w, actions }: { workshop: WorkshopDto; actions: ReactNode }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { width } = useWindowDimensions();
  const [index, setIndex] = useState(0);
  const photos = w.photos ?? [];
  const heroWidth = width - HERO_MARGIN * 2;
  const height = Math.round(heroWidth * 0.54);

  return (
    <View style={{ marginHorizontal: HERO_MARGIN, marginTop: 4, height, borderRadius: 28, overflow: 'hidden', backgroundColor: colors.cardHighlight }}>
      {photos.length ? (
        <ScrollView
          horizontal
          pagingEnabled
          showsHorizontalScrollIndicator={false}
          onMomentumScrollEnd={(e) => setIndex(Math.round(Math.abs(e.nativeEvent.contentOffset.x) / heroWidth))}
        >
          {photos.map((uri) => (
            <Image key={uri} source={{ uri }} style={{ width: heroWidth, height }} contentFit="cover" accessibilityLabel={w.name ?? undefined} />
          ))}
        </ScrollView>
      ) : (
        <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
          <Icon icon={Camera} size={36} color={colors.textTertiary} />
        </View>
      )}
      <View className="flex-row items-center" style={{ position: 'absolute', top: 12, left: 12, right: 12, gap: 8 }}>
        <BackButton />
        <View style={{ flex: 1 }} />
        {actions}
      </View>
      {photos.length > 1 ? (
        <View style={{ position: 'absolute', bottom: 12, end: 12, paddingHorizontal: 10, paddingVertical: 4, borderRadius: 999, backgroundColor: colors.card }}>
          <Text weight={500} style={{ fontSize: 13 }}>
            {t('photoCounter', { index: localizeDigits(index + 1), total: localizeDigits(photos.length) })}
          </Text>
        </View>
      ) : null}
    </View>
  );
}

function PressHeart({ active, onPress, label }: { active: boolean; onPress: () => void; label: string }) {
  const { colors } = useTheme();
  return (
    <View>
      <RoundButton icon={Heart} onPress={onPress} accessibilityLabel={label} />
      {active ? (
        <View pointerEvents="none" style={{ position: 'absolute', inset: 0, alignItems: 'center', justifyContent: 'center' }}>
          <Icon icon={Heart} size={22} weight="fill" color={colors.error} />
        </View>
      ) : null}
    </View>
  );
}

/** Rows grouped into one card with dividers. */
function Group({ children }: { children: ReactNode[] }) {
  return (
    <Card padding={0}>
      {children.map((c, i) => (
        <View key={i} style={{ paddingHorizontal: 16 }}>
          {i > 0 ? <Divider /> : null}
          {c}
        </View>
      ))}
    </Card>
  );
}

function Row({ children, compact }: { children: ReactNode; compact?: boolean }) {
  return (
    <View className="flex-row items-center" style={{ gap: 12, paddingVertical: compact ? 14 : 12 }}>
      {children}
    </View>
  );
}
