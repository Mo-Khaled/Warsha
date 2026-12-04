/**
 * Port of workshop_search_screen.dart and workshop_search_cubit.dart:
 * name search (live from 3 characters), category, filters, favourites, and the
 * one-time location prompt that switches to nearby results.
 */
import { useEffect, useMemo, useRef, useState } from 'react';
import { ScrollView, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useMutation, useQuery } from '@tanstack/react-query';
import { MaterialIcons } from '@expo/vector-icons';
import {
  deleteFavoriteWorkshopWorkshopId,
  getGetFavoriteWorkshopQueryKey,
  getWorkshopNearby,
  getWorkshopSearch,
  postFavoriteWorkshopWorkshopId,
  type FavoriteWorkshopDto,
  type WorkshopDto,
} from '@warsha/api';
import { AppButton, AppTextField, Card, Chip, PressScale, QueryList, RatingStars, Screen, Text, toast, WorkshopAvatar } from '@/components/ui';
import { errorMessage } from '@/lib/errors';
import { localizeDigits } from '@/lib/locale';
import { askLocationRationale, getLocation, hasLocationPermission, openAppSettings, type LocationIssue } from '@/lib/location';
import { localizeServiceCategory } from '@/lib/lookupLocalizations';
import { queryClient } from '@/lib/api';
import { prefs, PrefKey } from '@/lib/storage';
import { useTheme } from '@/theme/ThemeProvider';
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
  const [showFilters, setShowFilters] = useState(false);
  const [categoryId, setCategoryId] = useState<string | null>(null);
  const favoriteIds = useFavoriteIds();
  const { categories, services } = useServiceCatalog();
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

  const header = (
    <View style={{ gap: 12, marginBottom: 12 }}>
      <AppTextField
        label={t('searchWorkshopsByName')}
        value={query}
        onChangeText={onQueryChange}
        returnKeyType="search"
        onSubmitEditing={() => setSource({ kind: 'search', query: query.trim() })}
        prefix={<MaterialIcons name="search" size={20} color={colors.textSecondary} />}
      />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 8 }}>
        <Chip
          icon="tune"
          label={`${t('filtersTitle')}${activeFilterCount(filters) ? ` (${localizeDigits(activeFilterCount(filters))})` : ''}`}
          selected={showFilters}
          onPress={() => setShowFilters((s) => !s)}
        />
        <Chip label={t('all')} selected={!categoryId} onPress={() => setCategoryId(null)} />
        {categories.map((c) => (
          <Chip key={c.id} label={localizeServiceCategory(c.name)} selected={categoryId === c.id} onPress={() => setCategoryId(c.id!)} />
        ))}
      </ScrollView>
      {showFilters ? (
        <Card>
          <View className="flex-row flex-wrap" style={{ gap: 8 }}>
            <Chip label={t('filterRatingHigh')} selected={filters.minRating} onPress={() => setFilters((f) => ({ ...f, minRating: !f.minRating }))} />
            <Chip label={t('filterOpenNow')} selected={filters.openNow} onPress={() => setFilters((f) => ({ ...f, openNow: !f.openNow }))} />
            <Chip label={t('premiumLabel')} selected={filters.premium} onPress={() => setFilters((f) => ({ ...f, premium: !f.premium }))} />
            <Chip label={t('filterWithin5km')} selected={filters.nearby} onPress={() => void toggleNearbyFilter(!filters.nearby)} />
            <Chip label={t('filterFavoritesOnly')} selected={filters.favoritesOnly} onPress={() => setFilters((f) => ({ ...f, favoritesOnly: !f.favoritesOnly }))} />
          </View>
          <View style={{ marginTop: 12 }}>
            <AppButton outlined text={t('clearAll')} onPress={() => setFilters(NO_FILTERS)} />
          </View>
        </Card>
      ) : null}
      {locationIssue ? (
        <Card>
          <Text>{locationIssue === 'servicesDisabled' ? t('locationServicesOffBanner') : t('locationPermissionNeededBanner')}</Text>
          <View className="flex-row" style={{ gap: 12, marginTop: 12 }}>
            <View style={{ flex: 1 }}>
              <AppButton outlined text={t('openLocationSettingsAction')} onPress={openAppSettings} />
            </View>
            <View style={{ flex: 1 }}>
              <AppButton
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
      {results.data?.fallback ? <Text style={{ color: colors.textMuted }}>{t('noNearbyWorkshopsShowingAll')}</Text> : null}
    </View>
  );

  return (
    <Screen showBack={false} title={t('findAWorkshop')}>
      <QueryList
        query={results}
        data={visible}
        keyExtractor={(w) => w.id!}
        header={header}
        empty={{ icon: 'store', message: t('noWorkshopResultsFound') }}
        renderItem={({ item }) => (
          <WorkshopRow
            workshop={item}
            distance={workshopDistanceKm(item, position)}
            isFavorite={favoriteIds.has(item.id!)}
            onToggleFavorite={() => favorite.mutate({ id: item.id!, add: !favoriteIds.has(item.id!) })}
          />
        )}
      />
    </Screen>
  );
}

function WorkshopRow({
  workshop: w,
  distance,
  isFavorite,
  onToggleFavorite,
}: {
  workshop: WorkshopDto;
  distance: number | null;
  isFavorite: boolean;
  onToggleFavorite: () => void;
}) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Card onPress={() => router.push({ pathname: '/customer/workshops/[id]', params: { id: w.id! } })}>
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <WorkshopAvatar name={w.name ?? ''} photos={w.photos} size={52} />
        <View style={{ flex: 1 }}>
          <Text weight={700}>
            {w.name}
            {w.matchedBranchName ? ` · ${t('branchSuffix', { branch: w.matchedBranchName })}` : ''}
          </Text>
          <View className="flex-row items-center" style={{ gap: 6, marginTop: 4 }}>
            <RatingStars rating={w.ratingAverage ?? 0} size={14} />
            <Text style={{ color: colors.textMuted, fontSize: 12 }}>{t('reviewsCount', { count: w.reviewCount ?? 0 })}</Text>
          </View>
          <Text style={{ color: colors.textMuted, fontSize: 12, marginTop: 2 }}>
            {[w.isOpen ? t('open') : t('closed'), distance != null ? `${localizeDigits(distance.toFixed(1))} ${t('km')}` : null, w.isPremium || w.isFeatured ? t('premiumLabel') : null]
              .filter(Boolean)
              .join(' · ')}
          </Text>
        </View>
        <PressScale onPress={onToggleFavorite} accessibilityLabel={t('filterFavoritesOnly')} accessibilityState={{ selected: isFavorite }} style={{ padding: 8 }}>
          <MaterialIcons name={isFavorite ? 'favorite' : 'favorite-border'} size={22} color={isFavorite ? colors.error : colors.textTertiary} />
        </PressScale>
      </View>
      <View style={{ marginTop: 12 }}>
        <AppButton outlined text={t('quickBook')} onPress={() => void startBooking(w.id!)} />
      </View>
    </Card>
  );
}
