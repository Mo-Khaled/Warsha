import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/localization/lookup_localizations.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/page_back_button.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/features/customer/presentation/widgets/dashboard_extra_sections.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/data/repositories/workshop_repository.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_search_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

/// Below this many typed characters we don't bother hitting the backend or
/// showing suggestions — too noisy and too many requests for 1-2 chars.
const _minLiveSearchLength = 3;
const _liveSearchDebounce = Duration(milliseconds: 300);
const _maxSuggestions = 5;

enum _LocationIssue { permissionNeeded, servicesDisabled }

enum _SortOption {
  nearest('Nearest'),
  highestRated('Highest Rated'),
  mostReviewed('Most Reviewed'),
  openNow('Open Now'),
  alphabetical('Alphabetically');

  final String label;
  const _SortOption(this.label);
}

typedef _WorkshopFilters = ({
  bool minRating,
  bool openNow,
  bool premium,
  bool nearby,
  bool favoritesOnly,
});

_WorkshopFilters _copyFilters(
  _WorkshopFilters filters, {
  bool? minRating,
  bool? openNow,
  bool? premium,
  bool? nearby,
  bool? favoritesOnly,
}) => (
  minRating: minRating ?? filters.minRating,
  openNow: openNow ?? filters.openNow,
  premium: premium ?? filters.premium,
  nearby: nearby ?? filters.nearby,
  favoritesOnly: favoritesOnly ?? filters.favoritesOnly,
);

const _clearedFilters = (
  minRating: false,
  openNow: false,
  premium: false,
  nearby: false,
  favoritesOnly: false,
);

class WorkshopSearchScreen extends StatefulWidget {
  const WorkshopSearchScreen({super.key});

  @override
  State<WorkshopSearchScreen> createState() => _WorkshopSearchScreenState();
}

class _WorkshopSearchScreenState extends State<WorkshopSearchScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  String _query = '';
  String? _selectedCategoryId;
  _WorkshopFilters _filters = _clearedFilters;
  final _SortOption _sort = _SortOption.highestRated;

  Position? _userPosition;
  Set<String> _favoriteIds = {};
  Timer? _liveSearchTimer;
  bool _nearbyPromptDismissed = false;
  bool _nearbyPromptShown = false;
  _LocationIssue? _locationIssue;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() => setState(() {}));
    context.read<LookupCubit>().loadAll();
    _loadFavorites();
    _loadInitialWorkshops();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeShowNearbyLocationPrompt();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _liveSearchTimer?.cancel();
    super.dispose();
  }

  int get _activeFilterCount => [
    _filters.minRating,
    _filters.openNow,
    _filters.premium,
    _filters.nearby,
    _filters.favoritesOnly,
  ].where((isOn) => isOn).length;

  Future<void> _openFiltersSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _FiltersSheet(
        filters: _filters,
        onFiltersChanged: (f) => setState(() => _filters = f),
        onNearbyToggle: _setNearbyFilter,
        onApply: _runSearch,
      ),
    );
  }

  Future<void> _loadFavorites() async {
    final result = await sl<WorkshopRepository>().getFavoriteWorkshopIds();
    if (!mounted) return;
    result.fold((_) {}, (ids) => setState(() => _favoriteIds = ids.toSet()));
  }

  Future<void> _toggleFavorite(String workshopId) async {
    final wasFavorite = _favoriteIds.contains(workshopId);
    setState(() {
      if (wasFavorite) {
        _favoriteIds.remove(workshopId);
      } else {
        _favoriteIds.add(workshopId);
      }
    });

    final repository = sl<WorkshopRepository>();
    final result = wasFavorite
        ? await repository.removeFavorite(workshopId)
        : await repository.addFavorite(workshopId);

    if (!mounted) return;
    result.fold((failure) {
      setState(() {
        if (wasFavorite) {
          _favoriteIds.add(workshopId);
        } else {
          _favoriteIds.remove(workshopId);
        }
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message)));
    }, (_) {});
  }

  // Default open: the full catalog, same as the search button — featured
  // workshops are pinned to the top via _compareBySort rather than hiding
  // everything else. Nearby location is offered via a closable dialog after
  // the first frame.
  Future<void> _loadInitialWorkshops() async {
    if (!mounted) return;
    context.read<WorkshopSearchCubit>().search();
  }

  void _runSearch() {
    _searchFocusNode.unfocus();
    _liveSearchTimer?.cancel();
    context.read<WorkshopSearchCubit>().search(query: _query);
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _liveSearchTimer?.cancel();
    if (value.trim().length < _minLiveSearchLength) return;
    _liveSearchTimer = Timer(_liveSearchDebounce, () {
      if (!mounted) return;
      context.read<WorkshopSearchCubit>().search(query: _query);
    });
  }

  Future<bool> _setNearbyFilter(bool enabled) async {
    if (!enabled) {
      setState(() => _filters = _copyFilters(_filters, nearby: false));
      return true;
    }

    final hasLocation = await _ensureLocation(requestIfNeeded: true);
    if (!mounted || !hasLocation) return false;

    setState(() => _filters = _copyFilters(_filters, nearby: true));
    return true;
  }

  Future<void> _markLocationPromptShown() async {
    final prefs = sl<SharedPreferences>();
    await prefs.setBool(AppConstants.locationPromptShownKey, true);
  }

  /// One-time in-app location prompt. After the user answers once (Enable or
  /// Not now), we never show it again. On later visits, if the OS already
  /// granted permission, nearby workshops load silently.
  Future<void> _maybeShowNearbyLocationPrompt() async {
    if (_nearbyPromptShown || _nearbyPromptDismissed || _userPosition != null) {
      return;
    }
    _nearbyPromptShown = true;

    final prefs = sl<SharedPreferences>();
    final alreadyAsked =
        prefs.getBool(AppConstants.locationPromptShownKey) ?? false;

    try {
      final permission = await Geolocator.checkPermission();
      final alreadyGranted =
          permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
      if (alreadyGranted) {
        await _markLocationPromptShown();
        if (await _ensureLocation(requestIfNeeded: false)) {
          await _runNearbySearch();
        }
        return;
      }

      // Already asked once — do not prompt again; just keep the default list.
      if (alreadyAsked) return;
    } catch (_) {
      if (alreadyAsked) return;
      // Fall through to the closable dialog on first attempt.
    }

    if (!mounted || _nearbyPromptDismissed) return;
    await _showNearbyLocationDialog();
  }

  Future<void> _showNearbyLocationDialog() async {
    final l10n = S.of(context)!;
    // Persist before awaiting the dialog, not after — this screen is torn
    // down and recreated on every tab visit, so writing the flag only after
    // the dialog resolves leaves a window where a quick tab-switch-and-back
    // can recreate the screen before the write lands, re-showing the dialog.
    await _markLocationPromptShown();
    if (!mounted) return;
    final enable = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.allowLocationAccessTitle,
          style: TextStyle(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.enableLocationToSeeNearby,
          style: TextStyle(color: context.appColors.textMuted, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              l10n.notNow,
              style: TextStyle(color: context.appColors.textMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l10n.enableLocationAction,
              style: TextStyle(
                color: context.appColors.glowBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (enable != true) {
      setState(() => _nearbyPromptDismissed = true);
      return;
    }
    await _enableNearbyFromPrompt();
  }

  Future<void> _enableNearbyFromPrompt() async {
    // Our dialog already explained why — open the OS permission prompt next.
    // The OS remembers the grant; we only request once from this dialog.
    final ok = await _ensureLocation(requestIfNeeded: true);
    if (!mounted) return;
    setState(() => _nearbyPromptDismissed = true);
    if (ok) await _runNearbySearch();
  }

  Future<void> _runNearbySearch() async {
    final position = _userPosition;
    if (position == null || !mounted) return;
    _searchFocusNode.unfocus();
    setState(() {
      _filters = _copyFilters(_filters, nearby: true);
    });
    context.read<WorkshopSearchCubit>().searchNearby(
      position.latitude,
      position.longitude,
    );
  }

  /// How many times to re-check [Geolocator.isLocationServiceEnabled] before
  /// concluding location services are genuinely off. A single fixed-delay
  /// retry isn't always enough on real devices — this spreads a few checks
  /// over ~1.8s to absorb slower OS provider-state settle times (e.g. right
  /// after the user flips Location on in system settings).
  static const _serviceCheckRetryDelays = [
    Duration(milliseconds: 300),
    Duration(milliseconds: 600),
    Duration(milliseconds: 900),
  ];

  /// Resolves the current position. When [requestIfNeeded] is true and
  /// permission is still `denied`, triggers the OS permission prompt.
  /// Sets [_locationIssue] (rendered as a persistent banner) on failure
  /// instead of a transient SnackBar, so there's always a next action
  /// visible — whether this was triggered automatically or by the user.
  Future<bool> _ensureLocation({required bool requestIfNeeded}) async {
    if (_userPosition != null) return true;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestIfNeeded) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return false;
        if (requestIfNeeded) {
          setState(() => _locationIssue = _LocationIssue.permissionNeeded);
        }
        return false;
      }

      var servicesEnabled = await Geolocator.isLocationServiceEnabled();
      for (final delay in _serviceCheckRetryDelays) {
        if (servicesEnabled) break;
        await Future<void>.delayed(delay);
        servicesEnabled = await Geolocator.isLocationServiceEnabled();
      }
      if (!servicesEnabled) {
        if (!mounted) return false;
        setState(() => _locationIssue = _LocationIssue.servicesDisabled);
        return false;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      if (!mounted) return false;
      setState(() {
        _userPosition = position;
        _locationIssue = null;
      });
      return true;
    } catch (_) {
      if (!mounted) return false;
      if (requestIfNeeded) {
        setState(() => _locationIssue = _LocationIssue.permissionNeeded);
      }
      return false;
    }
  }

  Future<void> _retryLocationFromBanner() async {
    setState(() => _locationIssue = null);
    if (await _ensureLocation(requestIfNeeded: true)) {
      await _runNearbySearch();
    }
  }

  // Prefers the backend's precomputed distance (from the "nearby" endpoint,
  // already the minimum across the main location and active branches).
  // Falls back to a client-side scan for result sets that didn't come from
  // that endpoint (e.g. the plain name search with the "Nearby" filter
  // toggled on), mirroring the same main-location-vs-branches logic.
  double? _distanceKmTo(WorkshopModel workshop) {
    if (workshop.distanceKm != null) return workshop.distanceKm;
    if (_userPosition == null) return null;

    double? closest;
    if (workshop.latitude != null && workshop.longitude != null) {
      closest =
          Geolocator.distanceBetween(
            _userPosition!.latitude,
            _userPosition!.longitude,
            workshop.latitude!,
            workshop.longitude!,
          ) /
          1000;
    }
    for (final branch in workshop.branches ?? const []) {
      if (!branch.isActive ||
          branch.latitude == null ||
          branch.longitude == null) {
        continue;
      }
      final branchDistance =
          Geolocator.distanceBetween(
            _userPosition!.latitude,
            _userPosition!.longitude,
            branch.latitude!,
            branch.longitude!,
          ) /
          1000;
      if (closest == null || branchDistance < closest) closest = branchDistance;
    }
    return closest;
  }

  List<WorkshopModel> _applyFiltersAndSort(
    List<WorkshopModel> workshops,
    Set<String> selectedCategoryServiceIds,
  ) {
    final filtered = workshops
        .where((w) => _matchesFilters(w, selectedCategoryServiceIds))
        .toList();
    filtered.sort(_compareBySort);
    return filtered;
  }

  bool _matchesFilters(
    WorkshopModel w,
    Set<String> selectedCategoryServiceIds,
  ) {
    if (_query.isNotEmpty &&
        !w.name.toLowerCase().contains(_query.toLowerCase())) {
      return false;
    }
    if (_selectedCategoryId != null &&
        !(w.serviceIds ?? const []).any(selectedCategoryServiceIds.contains)) {
      return false;
    }
    if (_filters.minRating && w.ratingAverage < 4.5) return false;
    if (_filters.openNow && !w.isOpen) return false;
    if (_filters.premium && w.isPremium != true) return false;
    if (_filters.favoritesOnly && !_favoriteIds.contains(w.id)) return false;
    if (_filters.nearby) {
      final distance = _distanceKmTo(w);
      if (distance == null || distance > 5) return false;
    }
    return true;
  }

  int _compareBySort(WorkshopModel a, WorkshopModel b) {
    // Featured workshops are pinned to the top of the list regardless of
    // sort option, so they're visible immediately without any filter.
    if (a.isFeatured == true && b.isFeatured != true) return -1;
    if (b.isFeatured == true && a.isFeatured != true) return 1;
    switch (_sort) {
      case _SortOption.nearest:
        final da = _distanceKmTo(a) ?? double.infinity;
        final db = _distanceKmTo(b) ?? double.infinity;
        return da.compareTo(db);
      case _SortOption.highestRated:
        return b.ratingAverage.compareTo(a.ratingAverage);
      case _SortOption.mostReviewed:
        return b.reviewCount.compareTo(a.reviewCount);
      case _SortOption.openNow:
        return (b.isOpen ? 1 : 0).compareTo(a.isOpen ? 1 : 0);
      case _SortOption.alphabetical:
        return a.name.compareTo(b.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final vehicleState = context.watch<VehicleListCubit>().state;
    if (vehicleState is VehicleListLoaded && vehicleState.vehicles.isEmpty) {
      return Scaffold(
        backgroundColor: context.appColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Row(children: [PageBackButton()]),
              ),
              Expanded(
                child: EmptyState(
                  icon: Icons.directions_car_outlined,
                  message: S.of(context)!.addVehicleFirstToSearch,
                  actionLabel: S.of(context)!.addVehicle,
                  onAction: () => context.push('/customer/vehicles/add'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final lookupState = context.watch<LookupCubit>().state;
    final categories = lookupState.serviceCategories;
    final servicesByCategory = <String, Set<String>>{};
    for (final svc in lookupState.services) {
      if (svc.categoryId == null) continue;
      servicesByCategory.putIfAbsent(svc.categoryId!, () => {}).add(svc.id);
    }
    final categoryServiceIds =
        servicesByCategory[_selectedCategoryId] ?? const <String>{};

    final searchState = context.watch<WorkshopSearchCubit>().state;
    final loadedWorkshops = searchState is WorkshopSearchLoaded
        ? searchState.workshops
        : const <WorkshopModel>[];
    final suggestionMatches = _query.trim().length < _minLiveSearchLength
        ? const <WorkshopModel>[]
        : loadedWorkshops
              .where((w) => w.name.toLowerCase().contains(_query.toLowerCase()))
              .take(_maxSuggestions)
              .toList();

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColors.gradientTop,
                    context.appColors.gradientMid,
                    context.appColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                    child: EntranceFadeSlide(
                      child: Row(
                        children: [
                          PageBackButton(),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.findAWorkshop,
                                  style: TextStyle(
                                    color: context.appColors.textPrimary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.48,
                                  ),
                                ),
                                Text(
                                  l10n.findTrustedWorkshopsNearYou,
                                  style: TextStyle(
                                    color: context.appColors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: EntranceFadeSlide(
                      delay: const Duration(milliseconds: 80),
                      child: _SearchBar(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onChanged: _onQueryChanged,
                        onSubmitted: (_) => _runSearch(),
                        suggestions: suggestionMatches,
                        onSuggestionTap: (workshop) {
                          _liveSearchTimer?.cancel();
                          _searchFocusNode.unfocus();
                          context.push('/customer/workshops/${workshop.id}');
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  EntranceFadeSlide(
                    delay: const Duration(milliseconds: 140),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 24),
                            child: _FilterButton(
                              activeCount: _activeFilterCount,
                              onTap: _openFiltersSheet,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsetsDirectional.only(end: 24),
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                final isActive =
                                    _selectedCategoryId == category.id;
                                return _FilterChip(
                                  label: localizeServiceCategory(
                                    context,
                                    category.name,
                                  ),
                                  isActive: isActive,
                                  onTap: () => setState(() {
                                    _selectedCategoryId = isActive
                                        ? null
                                        : category.id;
                                  }),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_query.isEmpty) ...[
                    EntranceFadeSlide(
                      delay: const Duration(milliseconds: 180),
                      child: _FeaturedWorkshopsRow(workshops: loadedWorkshops),
                    ),
                  ],
                  if (_locationIssue != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      child: _LocationIssueBanner(
                        issue: _locationIssue!,
                        onRetry: _retryLocationFromBanner,
                        onDismiss: () => setState(() => _locationIssue = null),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: TirePullToRefresh(
                      onRefresh: _loadInitialWorkshops,
                      child: BlocBuilder<WorkshopSearchCubit, WorkshopSearchState>(
                        builder: (context, state) {
                          if (state is WorkshopSearchLoading) {
                            return ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                0,
                                24,
                                112,
                              ),
                              itemCount: 4,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, _) =>
                                  const SkeletonCard(height: 280),
                            );
                          }
                          if (state is WorkshopSearchError) {
                            return Center(
                              child: Text(
                                state.message,
                                style: TextStyle(
                                  color: context.appColors.error,
                                ),
                              ),
                            );
                          }
                          if (state is WorkshopSearchLoaded) {
                            final results = _applyFiltersAndSort(
                              state.workshops,
                              categoryServiceIds,
                            );
                            if (results.isEmpty) {
                              return EmptyState(
                                icon: Icons.store_outlined,
                                message: l10n.noWorkshopResultsFound,
                              );
                            }
                            return Column(
                              children: [
                                if (state.isNearbyFallback)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      0,
                                      24,
                                      10,
                                    ),
                                    child: Text(
                                      l10n.noNearbyWorkshopsShowingAll,
                                      style: TextStyle(
                                        color: context.appColors.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      0,
                                      24,
                                      112,
                                    ),
                                    itemCount: results.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final workshop = results[index];
                                      return EntranceFadeSlide(
                                        delay: Duration(
                                          milliseconds: 40 * index.clamp(0, 6),
                                        ),
                                        child: _WorkshopCard(
                                          workshop: workshop,
                                          distanceKm: _distanceKmTo(workshop),
                                          matchedBranchName:
                                              workshop.matchedBranchName,
                                          isFavorite: _favoriteIds.contains(
                                            workshop.id,
                                          ),
                                          onToggleFavorite: () =>
                                              _toggleFavorite(workshop.id),
                                          onTap: () => context.push(
                                            '/customer/workshops/${workshop.id}',
                                          ),
                                          onQuickBook: () => context.push(
                                            '/customer/bookings/create',
                                            extra: workshop.id,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final List<WorkshopModel> suggestions;
  final ValueChanged<WorkshopModel> onSuggestionTap;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.suggestions,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFocused = focusNode.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 56,
                    decoration: BoxDecoration(
                      color: context.appColors.card.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isFocused
                            ? context.appColors.glowBlue
                            : context.appColors.border,
                        width: isFocused ? 1.5 : 1,
                      ),
                      boxShadow: isFocused
                          ? [
                              BoxShadow(
                                color: context.appColors.glowBlue.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 20,
                              ),
                            ]
                          : null,
                    ),
                    child: TextFormField(
                      controller: controller,
                      focusNode: focusNode,
                      textInputAction: TextInputAction.search,
                      onChanged: onChanged,
                      onFieldSubmitted: onSubmitted,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 14,
                        height: 1.2,
                      ),
                      cursorColor: context.appColors.glowBlue,
                      decoration: InputDecoration(
                        hintText: S.of(context)!.searchWorkshopsByName,
                        hintStyle: TextStyle(
                          color: context.appColors.textTertiary,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 0,
                          vertical: 18,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: context.appColors.textMuted,
                        ),
                        suffixIcon: controller.text.isEmpty
                            ? null
                            : IconButton(
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: context.appColors.textMuted,
                                  size: 20,
                                ),
                                onPressed: () {
                                  controller.clear();
                                  onChanged('');
                                },
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _SearchButton(onTap: () => onSubmitted(controller.text)),
          ],
        ),
        if (suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestions
                  .map(
                    (workshop) => PressScale(
                      onTap: () => onSuggestionTap(workshop),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.card,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: context.appColors.border),
                        ),
                        child: Text(
                          workshop.name,
                          style: TextStyle(
                            color: context.appColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }
}

// ── Filter chip ──────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.fromLTRB(2, 0, 2, 4),
        decoration: const BoxDecoration(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isActive
                    ? context.appColors.glowBlue.withValues(alpha: 0.14)
                    : context.appColors.card.withValues(alpha: 0.66),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isActive
                      ? context.appColors.glowBlue.withValues(alpha: 0.44)
                      : context.appColors.border.withValues(alpha: 0.84),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? context.appColors.textPrimary
                      : context.appColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: isActive ? 20 : 0,
              height: 2,
              decoration: BoxDecoration(
                color: context.appColors.glowBlue,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Location issue banner ────────────────────────────────────────────────────

/// Persistent, dismissible inline banner shown when nearby search couldn't
/// resolve a location — replaces the old transient SnackBar so the user
/// always has a next action (open settings / retry) instead of a message
/// that flashes and disappears, whether this was triggered automatically or
/// by the user toggling "Nearby".
class _LocationIssueBanner extends StatelessWidget {
  final _LocationIssue issue;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  const _LocationIssueBanner({
    required this.issue,
    required this.onRetry,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    final message = issue == _LocationIssue.servicesDisabled
        ? l10n.locationServicesOffBanner
        : l10n.locationPermissionNeededBanner;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appColors.card.withValues(alpha: 0.66),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_off_rounded,
            color: context.appColors.textMuted,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    PressScale(
                      onTap: () => issue == _LocationIssue.servicesDisabled
                          ? Geolocator.openLocationSettings()
                          : Geolocator.openAppSettings(),
                      child: Text(
                        l10n.openLocationSettingsAction,
                        style: TextStyle(
                          color: context.appColors.glowBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    PressScale(
                      onTap: onRetry,
                      child: Text(
                        l10n.retry,
                        style: TextStyle(
                          color: context.appColors.glowBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PressScale(
            onTap: onDismiss,
            child: Icon(
              Icons.close_rounded,
              color: context.appColors.textTertiary,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Featured workshops row ───────────────────────────────────────────────────

/// Horizontal strip of admin/subscription-featured workshops, sourced from
/// the same [WorkshopSearchCubit] results already loaded for this screen —
/// no separate API call. Renders nothing while browsing without any
/// featured workshops in the current result set.
class _FeaturedWorkshopsRow extends StatelessWidget {
  final List<WorkshopModel> workshops;

  const _FeaturedWorkshopsRow({required this.workshops});

  @override
  Widget build(BuildContext context) {
    final featured = workshops.where((w) => w.isFeatured == true).toList();
    if (featured.isEmpty) return const SizedBox.shrink();

    final l10n = S.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              l10n.featuredWorkshopLabel,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: featured.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) => SizedBox(
                width: 300,
                child: FeaturedWorkshopCard(workshop: featured[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Explicit search trigger ──────────────────────────────────────────────────

class _SearchButton extends StatelessWidget {
  final VoidCallback onTap;

  const _SearchButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.96,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: context.appColors.glowBlue,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: context.appColors.glowBlue.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          Icons.search_rounded,
          size: 24,
          color: context.appColors.textPrimary,
        ),
      ),
    );
  }
}

// ── Filters entry point (button + count badge) ──────────────────────────────

class _FilterButton extends StatelessWidget {
  final int activeCount;
  final VoidCallback onTap;

  const _FilterButton({required this.activeCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = activeCount > 0;
    return PressScale(
      onTap: onTap,
      scaleTo: 0.96,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isActive ? context.appColors.glowBlue : context.appColors.card,
          borderRadius: BorderRadius.circular(28),
          border: isActive ? null : Border.all(color: context.appColors.border),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: context.appColors.glowBlue.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 22,
              color: isActive
                  ? context.appColors.textPrimary
                  : context.appColors.textMuted,
            ),
            if (isActive)
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 16,
                  height: 16,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.appColors.textPrimary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.appColors.glowBlue,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    '$activeCount',
                    style: TextStyle(
                      color: context.appColors.glowBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
              ),
            if (!isActive)
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.appColors.border.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Filters bottom sheet ─────────────────────────────────────────────────────

class _FiltersSheet extends StatefulWidget {
  final _WorkshopFilters filters;
  final ValueChanged<_WorkshopFilters> onFiltersChanged;
  final Future<bool> Function(bool value) onNearbyToggle;
  final VoidCallback onApply;

  const _FiltersSheet({
    required this.filters,
    required this.onFiltersChanged,
    required this.onNearbyToggle,
    required this.onApply,
  });

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late _WorkshopFilters _local = widget.filters;

  void _update(_WorkshopFilters next) {
    setState(() => _local = next);
    widget.onFiltersChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  l10n.filtersTitle,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => _update(_clearedFilters),
                  child: Text(
                    l10n.clearAll,
                    style: TextStyle(color: context.appColors.glowBlue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _FilterSwitchRow(
              icon: Icons.star_rounded,
              label: l10n.filterRatingHigh,
              value: _local.minRating,
              onChanged: (v) => _update(_copyFilters(_local, minRating: v)),
            ),
            _FilterSwitchRow(
              icon: Icons.schedule_rounded,
              label: l10n.filterOpenNow,
              value: _local.openNow,
              onChanged: (v) => _update(_copyFilters(_local, openNow: v)),
            ),
            _FilterSwitchRow(
              icon: Icons.verified_rounded,
              label: l10n.premiumLabel,
              value: _local.premium,
              onChanged: (v) => _update(_copyFilters(_local, premium: v)),
            ),
            _FilterSwitchRow(
              icon: Icons.near_me_rounded,
              label: l10n.filterWithin5km,
              value: _local.nearby,
              onChanged: (v) async {
                final changed = await widget.onNearbyToggle(v);
                if (!mounted || !changed) return;
                _update(_copyFilters(_local, nearby: v));
              },
            ),
            _FilterSwitchRow(
              icon: Icons.favorite_rounded,
              label: l10n.filterFavoritesOnly,
              value: _local.favoritesOnly,
              onChanged: (v) => _update(_copyFilters(_local, favoritesOnly: v)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onApply();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appColors.glowBlue,
                  foregroundColor: context.appColors.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l10n.apply,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSwitchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FilterSwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: context.appColors.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 15,
                ),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: context.appColors.glowBlue,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Workshop card ────────────────────────────────────────────────────────────

class _WorkshopCard extends StatelessWidget {
  final WorkshopModel workshop;
  final double? distanceKm;
  final String? matchedBranchName;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;
  final VoidCallback onQuickBook;

  const _WorkshopCard({
    required this.workshop,
    required this.distanceKm,
    this.matchedBranchName,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
    required this.onQuickBook,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return PressScale(
      onTap: onTap,
      scaleTo: 0.97,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.appColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.appColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 130,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _WorkshopCover(workshop: workshop),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: PressScale(
                      onTap: onToggleFavorite,
                      scaleTo: 0.8,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite
                              ? context.appColors.error
                              : context.appColors.textPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  if (workshop.isPremium == true)
                    const Positioned(top: 10, left: 10, child: _PremiumBadge()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          workshop.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RatingStars(rating: workshop.ratingAverage, size: 14),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        l10n.reviewsCount(workshop.reviewCount),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.appColors.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _StatusDot(isOpen: workshop.isOpen),
                      if (distanceKm != null) ...[
                        const SizedBox(width: 10),
                        Text(
                          '${distanceKm!.toStringAsFixed(1)} ${l10n.km}',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.appColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (matchedBranchName != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            size: 13,
                            color: context.appColors.glowBlue,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              l10n.branchSuffix(matchedBranchName!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: context.appColors.glowBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (workshop.displayAddress != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        workshop.displayAddress!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.appColors.textMuted,
                        ),
                      ),
                    ),
                  if ((workshop.services ?? []).isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Builder(
                      builder: (context) {
                        final lookup = context.watch<LookupCubit>().state;
                        final labels = _categoryLabelsFor(
                          workshop.services!,
                          lookup,
                        );
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: labels
                              .take(3)
                              .map((label) => _ServiceChip(label: label))
                              .toList(),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  PressScale(
                    onTap: onQuickBook,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: context.appColors.glowBlue,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        l10n.quickBook,
                        style: TextStyle(
                          color: context.appColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumBadge extends StatelessWidget {
  const _PremiumBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.appColors.glowBlue,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_rounded,
            size: 12,
            color: context.appColors.textPrimary,
          ),
          const SizedBox(width: 4),
          Text(
            S.of(context)!.premiumLabel,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkshopCover extends StatelessWidget {
  final WorkshopModel workshop;

  const _WorkshopCover({required this.workshop});

  @override
  Widget build(BuildContext context) {
    final photo = (workshop.photos ?? const []).isEmpty
        ? null
        : workshop.photos!.first;

    if (photo != null) {
      return CachedNetworkImage(
        imageUrl: photo,
        fit: BoxFit.cover,
        memCacheWidth: 600,
        memCacheHeight: 260,
        placeholder: (_, _) =>
            const SkeletonBox(width: double.infinity, height: 130, radius: 0),
        errorWidget: (_, _, _) => _FallbackCover(workshop: workshop),
      );
    }

    return _FallbackCover(workshop: workshop);
  }
}

class _FallbackCover extends StatelessWidget {
  final WorkshopModel workshop;

  const _FallbackCover({required this.workshop});

  @override
  Widget build(BuildContext context) {
    final initial = workshop.name.trim().isEmpty
        ? 'W'
        : workshop.name.characters.first.toUpperCase();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF111827), context.appColors.glowBlue],
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  final bool isOpen;

  const _StatusDot({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? context.appColors.success : context.appColors.error;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          isOpen ? S.of(context)!.open : S.of(context)!.closed,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Collapses a workshop's granular selected services down to their broad
/// categories (AC, Brakes, etc.) for customer-facing display — the workshop
/// owner picks whole categories, so customers shouldn't see the individual
/// service names underneath.
List<String> _categoryLabelsFor(List<String> serviceNames, LookupState lookup) {
  if (lookup.services.isEmpty) return serviceNames;
  final labels = <String>{};
  for (final name in serviceNames) {
    final match = lookup.services.cast<ServiceModel?>().firstWhere(
      (s) => s?.name == name,
      orElse: () => null,
    );
    labels.add(match?.categoryName ?? name);
  }
  return labels.toList();
}

class _ServiceChip extends StatelessWidget {
  final String label;

  const _ServiceChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.appColors.glowBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.appColors.glowBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        localizeServiceCategory(context, label),
        style: TextStyle(
          color: context.appColors.glowBlue,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
