/**
 * Services and workshop search (references 14 and 15). Port of
 * workshop_search_screen.dart and workshop_search_cubit.dart:
 * name search (live from 3 characters), category, filters, favourites, and the
 * one-time location prompt that switches to nearby results.
 */
import { useEffect, useMemo, useRef, useState } from 'react';
import { BackHandler, ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation, useQuery } from '@tanstack/react-query';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import {
  deleteFavoriteWorkshopWorkshopId,
  getGetFavoriteWorkshopQueryKey,
  getWorkshopNearby,
  getWorkshopSearch,
  postFavoriteWorkshopWorkshopId,
  type FavoriteWorkshopDto,
  type WorkshopDto,
} from '@warsha/api';
import {
  AppButton,
  AppTextField,
  Badge,
  Card,
  Divider,
  FilterPill,
  FilterRow,
  Icon,
  IconTile,
  LargeTitleHeader,
  LoadingView,
  PressScale,
  QueryList,
  TAB_BAR_SPACE,
  Text,
  toast,
  TopBar,
  WorkshopAvatar,
} from '@/components/ui';
import {
  ArrowsDownUp,
  Disc,
  Drop,
  Engine,
  Heart,
  Lightning,
  ListMagnifyingGlass,
  MagnifyingGlass,
  MapPin,
  SealCheck,
  Snowflake,
  Star,
  Storefront,
  Tire,
  Wrench,
  X,
} from '@/components/ui/icons';
import type { AppIcon } from '@/components/ui/Icon';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { askLocationRationale, getLocation, hasLocationPermission, openAppSettings, type LocationIssue } from '@/lib/location';
import { localizeServiceCategory } from '@/lib/lookupLocalizations';
import { queryClient } from '@/lib/api';
import { prefs, PrefKey } from '@/lib/storage';
import { useTheme } from '@/theme/ThemeProvider';
import { categoryColors } from '@/theme/tokens';
import { useFavoriteIds, useServiceCatalog } from '../api';
import {
  activeFilterCount,
  filterAndSortWorkshops,
  LIVE_SEARCH_DEBOUNCE_MS,
  MIN_LIVE_SEARCH_LENGTH,
  NO_FILTERS,
  workshopDistanceKm,
  type LatLng,
  type WorkshopFilters,
} from '../logic/workshops';
import { startBooking } from './bookingLaunch';

type Source = { kind: 'search'; query: string } | { kind: 'nearby'; position: LatLng };

export function WorkshopSearchScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [query, setQuery] = useState('');
  const [source, setSource] = useState<Source>({ kind: 'search', query: '' });
  const [position, setPosition] = useState<LatLng | null>(null);
  const [locationIssue, setLocationIssue] = useState<LocationIssue | null>(null);
  const [filters, setFilters] = useState<WorkshopFilters>(NO_FILTERS);
  const [categoryId, setCategoryId] = useState<string | null>(null);
  const favoriteIds = useFavoriteIds();
  const { categories, services, isPending: catalogPending } = useServiceCatalog();
  const insets = useSafeAreaInsets();
  const debounce = useRef<ReturnType<typeof setTimeout>>(undefined);

  // Nearby with nothing in range falls back to the full list (isNearbyFallback).
  const results = useQuery({
    queryKey: ['workshop-search', source],
    queryFn: async ({ signal }) => {
      if (source.kind === 'search') {
        return { list: await getWorkshopSearch(source.query ? { query: source.query } : undefined, undefined, signal), fallback: false };
      }
      const nearby = await getWorkshopNearby(source.position, undefined, signal);
      if (nearby.length > 0) return { list: nearby, fallback: false };
      return { list: await getWorkshopSearch(undefined, undefined, signal), fallback: true };
    },
  });

  const applyNearby = (pos: LatLng) => {
    setPosition(pos);
    setLocationIssue(null);
    setFilters((f) => ({ ...f, nearby: true }));
    setSource({ kind: 'nearby', position: pos });
  };

  const ensureLocation = async (request: boolean) => {
    if (position) return position;
    const res = await getLocation({ request });
    if (res.ok) return res.position;
    if (res.issue) setLocationIssue(res.issue);
    return null;
  };

  // One-time prompt, or silent nearby search when permission already exists.
  useEffect(() => {
    let cancelled = false;
    void (async () => {
      if (await hasLocationPermission()) {
        prefs.setBool(PrefKey.locationPromptShown, true);
        const pos = await ensureLocation(false);
        if (pos && !cancelled) applyNearby(pos);
        return;
      }
      if (prefs.getBool(PrefKey.locationPromptShown) || cancelled) return;
      if (await askLocationRationale()) {
        const pos = await ensureLocation(true);
        if (pos && !cancelled) applyNearby(pos);
      }
    })();
    return () => {
      cancelled = true;
      clearTimeout(debounce.current);
    };
    // Runs once per visit, like Flutter's post-frame callback.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const onQueryChange = (v: string) => {
    setQuery(v);
    clearTimeout(debounce.current);
    if (v.trim().length < MIN_LIVE_SEARCH_LENGTH) return;
    debounce.current = setTimeout(() => setSource({ kind: 'search', query: v.trim() }), LIVE_SEARCH_DEBOUNCE_MS);
  };

  const toggleNearbyFilter = async (on: boolean) => {
    if (!on) return setFilters((f) => ({ ...f, nearby: false }));
    const pos = await ensureLocation(true);
    if (pos) {
      setPosition(pos);
      setFilters((f) => ({ ...f, nearby: true }));
    }
  };

  const favorite = useMutation({
    mutationFn: async ({ id, add }: { id: string; add: boolean }) => {
      await (add ? postFavoriteWorkshopWorkshopId(id) : deleteFavoriteWorkshopWorkshopId(id));
    },
    // Optimistic, rolled back on failure (as in Flutter).
    onMutate: async ({ id, add }) => {
      const key = getGetFavoriteWorkshopQueryKey();
      const prev = queryClient.getQueryData<FavoriteWorkshopDto[]>(key);
      queryClient.setQueryData<FavoriteWorkshopDto[]>(key, (old = []) =>
        add ? [...old, { workshopId: id }] : old.filter((f) => f.workshopId !== id),
      );
      return { prev };
    },
    onError: (e, _v, ctx) => {
      queryClient.setQueryData(getGetFavoriteWorkshopQueryKey(), ctx?.prev);
      toast.error(errorMessage(e, t));
    },
    onSettled: () => void queryClient.invalidateQueries({ queryKey: getGetFavoriteWorkshopQueryKey() }),
  });

  const categoryServiceIds = useMemo(
    () => (categoryId ? new Set(services.filter((s) => s.categoryId === categoryId).map((s) => s.id!)) : null),
    [categoryId, services],
  );
  const visible = useMemo(
    () => filterAndSortWorkshops(results.data?.list ?? [], { query, categoryServiceIds, filters, favoriteIds, user: position }),
    [results.data, query, categoryServiceIds, filters, favoriteIds, position],
  );

  // Landing (reference 14) is the category grid; a category, a search or
  // "all workshops" switches to the results (reference 15). Same screen, same
  // queries: only what is shown changes.
  const [showAll, setShowAll] = useState(false);
  const browsing = !categoryId && !showAll && query.trim().length < MIN_LIVE_SEARCH_LENGTH;
  const backToCategories = () => {
    clearTimeout(debounce.current);
    setCategoryId(null);
    setShowAll(false);
    setQuery('');
    if (source.kind === 'search' && source.query) setSource({ kind: 'search', query: '' });
  };
  useEffect(() => {
    if (browsing) return;
    const sub = BackHandler.addEventListener('hardwareBackPress', () => {
      backToCategories();
      return true;
    });
    return () => sub.remove();
  });

  const category = categories.find((c) => c.id === categoryId);
  const resultsTitle = category ? localizeServiceCategory(category.name) : t('findAWorkshop');
  const filterCount = activeFilterCount(filters);

  const resultsHeader = (
    <View style={{ gap: 12, marginBottom: 12 }}>
      <FilterRow>
        <FilterPill label={t('filterWithin5km')} selected={filters.nearby} onPress={() => void toggleNearbyFilter(!filters.nearby)} />
        <FilterPill label={t('filterOpenNow')} selected={filters.openNow} onPress={() => setFilters((f) => ({ ...f, openNow: !f.openNow }))} />
        <FilterPill label={t('filterRatingHigh')} selected={filters.minRating} onPress={() => setFilters((f) => ({ ...f, minRating: !f.minRating }))} />
        <FilterPill label={t('premiumLabel')} selected={filters.premium} onPress={() => setFilters((f) => ({ ...f, premium: !f.premium }))} />
        <FilterPill label={t('filterFavoritesOnly')} selected={filters.favoritesOnly} onPress={() => setFilters((f) => ({ ...f, favoritesOnly: !f.favoritesOnly }))} />
        {filterCount ? <FilterPill icon={X} label={t('clearAll')} onPress={() => setFilters(NO_FILTERS)} /> : null}
      </FilterRow>
      {locationIssue ? (
        <Card>
          <View className="flex-row" style={{ gap: 12 }}>
            <IconTile icon={MapPin} color={colors.warning} />
            <Text style={{ flex: 1, fontSize: 15, lineHeight: 21 }}>
              {locationIssue === 'servicesDisabled' ? t('locationServicesOffBanner') : t('locationPermissionNeededBanner')}
            </Text>
          </View>
          <View className="flex-row" style={{ gap: 10, marginTop: 14 }}>
            <View style={{ flex: 1 }}>
              <AppButton variant="neutral" size="small" text={t('openLocationSettingsAction')} onPress={openAppSettings} />
            </View>
            <View style={{ flex: 1 }}>
              <AppButton
                size="small"
                text={t('retry')}
                onPress={() => {
                  setLocationIssue(null);
                  void ensureLocation(true).then((pos) => pos && applyNearby(pos));
                }}
              />
            </View>
          </View>
        </Card>
      ) : null}
      {results.data ? (
        <Text style={{ color: colors.textSecondary, fontSize: 14 }}>
          {results.data.fallback ? t('noNearbyWorkshopsShowingAll') : t('resultsCount', { n: localizeDigits(visible.length) })}
        </Text>
      ) : null}
    </View>
  );

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      {browsing ? <LargeTitleHeader title={t('services')} /> : <TopBar title={resultsTitle} onBack={backToCategories} />}
      <View style={{ paddingHorizontal: 20, paddingBottom: 12 }}>
        <AppTextField
          placeholder={t('searchWorkshopsByName')}
          value={query}
          onChangeText={onQueryChange}
          returnKeyType="search"
          onSubmitEditing={() => {
            setSource({ kind: 'search', query: query.trim() });
            if (query.trim()) setShowAll(true);
          }}
          icon={MagnifyingGlass}
          accessibilityLabel={t('searchWorkshopsByName')}
        />
      </View>
      {browsing ? (
        <ScrollView contentContainerStyle={{ paddingHorizontal: 20, paddingTop: 8, paddingBottom: TAB_BAR_SPACE + insets.bottom + 20 }} showsVerticalScrollIndicator={false}>
          <View className="flex-row items-center" style={{ marginBottom: 12 }}>
            <Text variant="title2" accessibilityRole="header" style={{ flex: 1 }}>
              {t('serviceCategoriesTitle')}
            </Text>
            <PressScale haptic={false} accessibilityRole="button" onPress={() => setShowAll(true)} style={{ paddingVertical: 6 }}>
              <Text weight={600} style={{ fontSize: 15, textDecorationLine: 'underline' }}>
                {t('allWorkshops')}
              </Text>
            </PressScale>
          </View>
          {catalogPending && categories.length === 0 ? (
            <LoadingView />
          ) : (
            <View className="flex-row flex-wrap" style={{ gap: 12 }}>
              {categories.map((c) => (
                <CategoryTile key={c.id} name={c.name} onPress={() => setCategoryId(c.id!)} />
              ))}
            </View>
          )}
        </ScrollView>
      ) : (
        <QueryList
          query={results}
          data={visible}
          keyExtractor={(w) => w.id!}
          header={resultsHeader}
          contentPadding={20}
          itemGap={0}
          bottomInset={TAB_BAR_SPACE + insets.bottom}
          empty={{ icon: Storefront, message: t('noWorkshopResultsFound') }}
          renderItem={({ item, index }) => (
            <WorkshopRow
              workshop={item}
              first={index === 0}
              last={index === visible.length - 1}
              distance={workshopDistanceKm(item, position)}
              isFavorite={favoriteIds.has(item.id!)}
              onToggleFavorite={() => favorite.mutate({ id: item.id!, add: !favoriteIds.has(item.id!) })}
            />
          )}
        />
      )}
    </View>
  );
}

/** Category icon and colour, by the lookup's English name. */
const CATEGORY_ICON: Record<string, AppIcon> = {
  maintenance: Drop,
  engine: Engine,
  brakes: Disc,
  tires: Tire,
  electrical: Lightning,
  ac: Snowflake,
  suspension: ArrowsDownUp,
  inspection: ListMagnifyingGlass,
};

function categoryKey(name?: string | null): string {
  return (name ?? '').trim().toLowerCase();
}

function CategoryTile({ name, onPress }: { name?: string | null; onPress: () => void }) {
  const { colors, scheme } = useTheme();
  const key = categoryKey(name);
  const palette: Record<string, string> = categoryColors[scheme];
  const label = localizeServiceCategory(name);
  return (
    <View style={{ width: '47.9%', flexGrow: 1 }}>
      <Card onPress={onPress} accessibilityLabel={label}>
        <View style={{ minHeight: 84, justifyContent: 'space-between', gap: 14 }}>
          <Icon icon={CATEGORY_ICON[key] ?? Wrench} size={32} color={palette[key] ?? colors.textPrimary} weight="fill" />
          <Text variant="headline" numberOfLines={1}>
            {label}
          </Text>
        </View>
      </Card>
    </View>
  );
}

function WorkshopRow({
  workshop: w,
  first,
  last,
  distance,
  isFavorite,
  onToggleFavorite,
}: {
  workshop: WorkshopDto;
  first: boolean;
  last: boolean;
  distance: number | null;
  isFavorite: boolean;
  onToggleFavorite: () => void;
}) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const open = () => router.push({ pathname: '/customer/workshops/[id]', params: { id: w.id! } });
  const radius = 22;
  return (
    <View
      style={{
        backgroundColor: colors.card,
        borderTopLeftRadius: first ? radius : 0,
        borderTopRightRadius: first ? radius : 0,
        borderBottomLeftRadius: last ? radius : 0,
        borderBottomRightRadius: last ? radius : 0,
        paddingHorizontal: 16,
      }}
    >
      {!first ? <Divider /> : null}
      <PressScale haptic={false} onPress={open} accessibilityRole="button" accessibilityLabel={w.name ?? undefined} style={{ flexDirection: 'row', gap: 14, paddingVertical: 16 }}>
        <View>
          <WorkshopAvatar name={w.name ?? ''} photos={w.photos} size={76} />
          <PressScale
            onPress={onToggleFavorite}
            accessibilityRole="button"
            accessibilityLabel={t('filterFavoritesOnly')}
            accessibilityState={{ selected: isFavorite }}
            style={{ position: 'absolute', top: -6, end: -6, width: 30, height: 30, borderRadius: 15, backgroundColor: colors.card, alignItems: 'center', justifyContent: 'center' }}
          >
            <Icon icon={Heart} size={17} weight={isFavorite ? 'fill' : 'regular'} color={isFavorite ? colors.error : colors.textSecondary} />
          </PressScale>
        </View>
        <View style={{ flex: 1, gap: 6 }}>
          <View className="flex-row items-start" style={{ gap: 8 }}>
            <Text variant="headline" style={{ flex: 1 }} numberOfLines={2}>
              {w.name}
              {w.matchedBranchName ? ` · ${t('branchSuffix', { branch: w.matchedBranchName })}` : ''}
            </Text>
            {w.isPremium || w.isFeatured ? <Badge label={t('premiumLabel')} icon={SealCheck} size="small" /> : null}
          </View>
          <View className="flex-row items-center flex-wrap" style={{ columnGap: 10, rowGap: 2 }}>
            <View className="flex-row items-center" style={{ gap: 4 }}>
              <Icon icon={Star} size={15} weight="fill" color={colors.textPrimary} />
              <Text weight={600} style={{ fontSize: 14 }}>
                {localizeDigits((w.ratingAverage ?? 0).toFixed(1))}
              </Text>
              <Text style={{ fontSize: 14, color: colors.textSecondary }}>({localizeDigits(w.reviewCount ?? 0)})</Text>
            </View>
            {distance != null ? (
              <Text style={{ fontSize: 14, color: colors.textSecondary }}>
                {localizeDigits(distance.toFixed(1))} {t('km')}
              </Text>
            ) : null}
            <View className="flex-row items-center" style={{ gap: 5 }}>
              <View style={{ width: 7, height: 7, borderRadius: 4, backgroundColor: w.isOpen ? colors.success : colors.textTertiary }} />
              <Text weight={600} style={{ fontSize: 14, color: w.isOpen ? colors.textPrimary : colors.textSecondary }}>
                {w.isOpen ? t('open') : t('closed')}
              </Text>
            </View>
          </View>
          <View style={{ alignSelf: 'flex-start', marginTop: 4 }}>
            <AppButton variant="neutral" size="small" icon={Lightning} text={t('quickBook')} onPress={() => void startBooking(w.id!)} />
          </View>
        </View>
      </PressScale>
    </View>
  );
}
