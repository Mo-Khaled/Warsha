import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/page_back_button.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_search_cubit.dart';
import 'package:warsha_app/injection_container.dart';

const _serviceCategories = [
  'Engine',
  'Transmission',
  'Electrical',
  'Brakes',
  'AC',
  'Oil Change',
  'Tires',
  'Suspension',
  'Body Repair',
  'Diagnostics',
];

const _searchSuggestions = [
  'BMW',
  'Mercedes',
  'Brake',
  'Oil Change',
  'Battery',
  'AC Repair',
  'Suspension',
];

enum _SortOption {
  nearest('Nearest'),
  highestRated('Highest Rated'),
  mostReviewed('Most Reviewed'),
  openNow('Open Now'),
  alphabetical('Alphabetically');

  final String label;
  const _SortOption(this.label);
}

class WorkshopSearchScreen extends StatefulWidget {
  const WorkshopSearchScreen({super.key});

  @override
  State<WorkshopSearchScreen> createState() => _WorkshopSearchScreenState();
}

class _WorkshopSearchScreenState extends State<WorkshopSearchScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  String _query = '';
  String? _selectedCategory;
  bool _minRatingFilter = false;
  bool _openNowFilter = false;
  bool _premiumFilter = false;
  bool _favoritesFilter = false;
  bool _nearbyFilter = false;
  _SortOption _sort = _SortOption.highestRated;

  Position? _userPosition;
  Set<String> _favoriteIds = {};

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() => setState(() {}));
    _loadFavorites();
    _loadInitialWorkshops();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _loadFavorites() {
    final saved =
        sl<SharedPreferences>().getStringList(AppConstants.favoriteWorkshopIdsKey);
    if (saved != null) setState(() => _favoriteIds = saved.toSet());
  }

  Future<void> _toggleFavorite(String workshopId) async {
    setState(() {
      if (_favoriteIds.contains(workshopId)) {
        _favoriteIds.remove(workshopId);
      } else {
        _favoriteIds.add(workshopId);
      }
    });
    await sl<SharedPreferences>().setStringList(
      AppConstants.favoriteWorkshopIdsKey,
      _favoriteIds.toList(),
    );
  }

  // Loads workshops immediately on open — using the user's location silently
  // if permission was already granted, otherwise the default list. Never
  // prompts for permission on cold open; that only happens if the user
  // explicitly filters/sorts by distance.
  Future<void> _loadInitialWorkshops() async {
    final permission = await Geolocator.checkPermission();
    final hasPermission = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    if (hasPermission && await Geolocator.isLocationServiceEnabled()) {
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
          ),
        );
        if (!mounted) return;
        setState(() => _userPosition = position);
        context.read<WorkshopSearchCubit>().searchNearby(
              position.latitude,
              position.longitude,
            );
        return;
      } catch (_) {
        // Fall through to the default list below.
      }
    }
    if (!mounted) return;
    context.read<WorkshopSearchCubit>().search();
  }

  Future<void> _ensureLocation() async {
    if (_userPosition != null) return;
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final requested = await Geolocator.requestPermission();
      if (requested == LocationPermission.denied ||
          requested == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permission is required for this'),
          ),
        );
        return;
      }
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enable location services')),
      );
      return;
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
    );
    if (mounted) setState(() => _userPosition = position);
  }

  double? _distanceKmTo(WorkshopModel workshop) {
    if (_userPosition == null ||
        workshop.latitude == null ||
        workshop.longitude == null) {
      return null;
    }
    return Geolocator.distanceBetween(
          _userPosition!.latitude,
          _userPosition!.longitude,
          workshop.latitude!,
          workshop.longitude!,
        ) /
        1000;
  }

  List<WorkshopModel> _applyFiltersAndSort(List<WorkshopModel> workshops) {
    final filtered = workshops.where(_matchesFilters).toList();
    filtered.sort(_compareBySort);
    return filtered;
  }

  bool _matchesFilters(WorkshopModel w) {
    if (_query.isNotEmpty &&
        !w.name.toLowerCase().contains(_query.toLowerCase())) {
      return false;
    }
    if (_selectedCategory != null &&
        !(w.services ?? const []).any(
          (s) => s.toLowerCase().contains(_selectedCategory!.toLowerCase()),
        )) {
      return false;
    }
    if (_minRatingFilter && w.ratingAverage < 4.5) return false;
    if (_openNowFilter && !w.isOpen) return false;
    if (_premiumFilter && w.isPremium != true) return false;
    if (_favoritesFilter && !_favoriteIds.contains(w.id)) return false;
    if (_nearbyFilter) {
      final distance = _distanceKmTo(w);
      if (distance == null || distance > 5) return false;
    }
    return true;
  }

  int _compareBySort(WorkshopModel a, WorkshopModel b) {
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
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.gradientTop,
                    AppColors.gradientMid,
                    AppColors.gradientBottom,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                  child: EntranceFadeSlide(
                    child: Row(
                      children: [
                        const PageBackButton(),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Find a Workshop',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.48,
                                ),
                              ),
                              const Text(
                                'Find trusted workshops near you',
                                style: TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _FavoritesToggle(
                          isActive: _favoritesFilter,
                          onTap: () => setState(
                            () => _favoritesFilter = !_favoritesFilter,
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
                      onChanged: (v) => setState(() => _query = v),
                      onSubmitted: (_) => setState(() {}),
                      suggestions: _query.isEmpty
                          ? const []
                          : _searchSuggestions
                              .where((s) =>
                                  s.toLowerCase().contains(_query.toLowerCase()))
                              .toList(),
                      onSuggestionTap: (s) {
                        _searchController.text = s;
                        setState(() => _query = s);
                        _searchFocusNode.unfocus();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                EntranceFadeSlide(
                  delay: const Duration(milliseconds: 140),
                  child: SizedBox(
                    height: 34,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      children: [
                        _FilterChip(
                          label: '⭐ 4.5+',
                          isActive: _minRatingFilter,
                          onTap: () => setState(
                              () => _minRatingFilter = !_minRatingFilter),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: '🟢 Open Now',
                          isActive: _openNowFilter,
                          onTap: () =>
                              setState(() => _openNowFilter = !_openNowFilter),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Premium',
                          isActive: _premiumFilter,
                          onTap: () =>
                              setState(() => _premiumFilter = !_premiumFilter),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: '📍 Within 5 km',
                          isActive: _nearbyFilter,
                          onTap: () async {
                            if (!_nearbyFilter) await _ensureLocation();
                            setState(() => _nearbyFilter = !_nearbyFilter);
                          },
                        ),
                        const SizedBox(width: 8),
                        _SortButton(
                          selected: _sort,
                          onSelected: (s) => setState(() => _sort = s),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                EntranceFadeSlide(
                  delay: const Duration(milliseconds: 200),
                  child: SizedBox(
                    height: 36,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      itemCount: _serviceCategories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = _serviceCategories[index];
                        final isActive = _selectedCategory == category;
                        return _FilterChip(
                          label: category,
                          isActive: isActive,
                          onTap: () => setState(
                            () => _selectedCategory = isActive ? null : category,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: BlocBuilder<WorkshopSearchCubit, WorkshopSearchState>(
                    builder: (context, state) {
                      if (state is WorkshopSearchLoading) {
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 112),
                          itemCount: 4,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (_, _) => const SkeletonCard(height: 280),
                        );
                      }
                      if (state is WorkshopSearchError) {
                        return Center(
                          child: Text(
                            state.message,
                            style: const TextStyle(color: AppColors.error),
                          ),
                        );
                      }
                      if (state is WorkshopSearchLoaded) {
                        final results = _applyFiltersAndSort(state.workshops);
                        if (results.isEmpty) {
                          return const EmptyState(
                            icon: Icons.store_outlined,
                            message: "No results found.\n"
                                'Try changing your filters or increasing '
                                'your search radius.',
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 112),
                          itemCount: results.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final workshop = results[index];
                            return EntranceFadeSlide(
                              delay: Duration(
                                milliseconds: 40 * index.clamp(0, 6),
                              ),
                              child: _WorkshopCard(
                                workshop: workshop,
                                distanceKm: _distanceKmTo(workshop),
                                isFavorite: _favoriteIds.contains(workshop.id),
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
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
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
  final List<String> suggestions;
  final ValueChanged<String> onSuggestionTap;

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
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.darkCard.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isFocused
                      ? AppColors.glowBlue
                      : AppColors.darkBorder,
                  width: isFocused ? 1.5 : 1,
                ),
                boxShadow: isFocused
                    ? [
                        BoxShadow(
                          color: AppColors.glowBlue.withValues(alpha: 0.3),
                          blurRadius: 20,
                        ),
                      ]
                    : null,
              ),
              child: AppTextField(
                controller: controller,
                focusNode: focusNode,
                hint: 'Search workshops, brands, services...',
                textInputAction: TextInputAction.search,
                onChanged: onChanged,
                onFieldSubmitted: onSubmitted,
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF9CA3AF),
                ),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF9CA3AF),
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
        if (suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestions
                  .map(
                    (s) => PressScale(
                      onTap: () => onSuggestionTap(s),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkCard,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.darkBorder),
                        ),
                        child: Text(
                          s,
                          style: const TextStyle(
                            color: Color(0xFFD1D5DB),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.glowBlue : AppColors.darkCard,
          borderRadius: BorderRadius.circular(999),
          border: isActive ? null : Border.all(color: AppColors.darkBorder),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.glowBlue.withValues(alpha: 0.3),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? Colors.white : const Color(0xFF9CA3AF),
          ),
        ),
      ),
    );
  }
}

class _FavoritesToggle extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _FavoritesToggle({required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.88,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.darkCard.withValues(alpha: 0.78),
          shape: BoxShape.circle,
          border: Border.all(
            color: isActive ? AppColors.error : AppColors.darkBorder,
          ),
        ),
        child: Icon(
          isActive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isActive ? AppColors.error : Colors.white,
          size: 20,
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  final _SortOption selected;
  final ValueChanged<_SortOption> onSelected;

  const _SortButton({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_SortOption>(
      initialValue: selected,
      onSelected: onSelected,
      color: AppColors.darkCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.darkBorder),
      ),
      itemBuilder: (context) => _SortOption.values
          .map(
            (option) => PopupMenuItem(
              value: option,
              child: Text(
                option.label,
                style: TextStyle(
                  color: option == selected ? AppColors.glowBlue : Colors.white,
                  fontWeight:
                      option == selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort_rounded, size: 15, color: Color(0xFF9CA3AF)),
            const SizedBox(width: 6),
            Text(
              selected.label,
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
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
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;
  final VoidCallback onQuickBook;

  const _WorkshopCard({
    required this.workshop,
    required this.distanceKm,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
    required this.onQuickBook,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.97,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.darkBorder),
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
                          color: isFavorite ? AppColors.error : Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  if (workshop.isPremium == true)
                    const Positioned(
                      top: 10,
                      left: 10,
                      child: _PremiumBadge(),
                    ),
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
                          style: const TextStyle(
                            color: Colors.white,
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
                        '${workshop.reviewCount} reviews',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _StatusDot(isOpen: workshop.isOpen),
                      if (distanceKm != null) ...[
                        const SizedBox(width: 10),
                        Text(
                          '${distanceKm!.toStringAsFixed(1)} km',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (workshop.address != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        workshop.address!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ),
                  if ((workshop.services ?? const []).isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: workshop.services!
                          .take(3)
                          .map((service) => _ServiceChip(label: service))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  PressScale(
                    onTap: onQuickBook,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.glowBlue,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Quick Book',
                        style: TextStyle(
                          color: Colors.white,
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
        color: AppColors.glowBlue,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: 12, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'Premium',
            style: TextStyle(
              color: Colors.white,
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111827), AppColors.glowBlue],
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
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
    final color = isOpen ? AppColors.success : AppColors.error;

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
          isOpen ? 'Open' : 'Closed',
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

class _ServiceChip extends StatelessWidget {
  final String label;

  const _ServiceChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.glowBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.glowBlue.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.glowBlue,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
