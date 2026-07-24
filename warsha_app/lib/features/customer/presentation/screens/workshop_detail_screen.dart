import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/utils/share_helper.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/animations/press_scale.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/announcement_cubit.dart';
import 'package:warsha_app/features/booking/presentation/utils/booking_launch_guard.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';
import 'package:warsha_app/features/review/data/repositories/review_repository.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/data/repositories/workshop_repository.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_detail_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class WorkshopDetailScreen extends StatefulWidget {
  final String workshopId;

  const WorkshopDetailScreen({super.key, required this.workshopId});

  @override
  State<WorkshopDetailScreen> createState() => _WorkshopDetailScreenState();
}

class _WorkshopDetailScreenState extends State<WorkshopDetailScreen> {
  bool _isFavorite = false;
  late final Future<List<ReviewModel>> _reviewsFuture;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
    sl<LookupCubit>().loadAll();
    _reviewsFuture = sl<ReviewRepository>()
        .getWorkshopReviews(widget.workshopId)
        .then((result) => result.fold((_) => const [], (reviews) => reviews));
  }

  Future<void> _loadFavoriteStatus() async {
    final result = await sl<WorkshopRepository>().getFavoriteWorkshopIds();
    if (!mounted) return;
    result.fold(
      (_) {},
      (ids) => setState(() => _isFavorite = ids.contains(widget.workshopId)),
    );
  }

  Future<void> _toggleFavorite() async {
    final wasFavorite = _isFavorite;
    setState(() => _isFavorite = !wasFavorite);

    final repository = sl<WorkshopRepository>();
    final result = wasFavorite
        ? await repository.removeFavorite(widget.workshopId)
        : await repository.addFavorite(widget.workshopId);

    if (!mounted) return;
    result.fold((failure) {
      setState(() => _isFavorite = wasFavorite);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message)));
    }, (_) {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkshopDetailCubit, WorkshopDetailState>(
      builder: (context, state) {
        final title = state is WorkshopDetailLoaded
            ? state.workshop.name
            : S.of(context)!.workshopFallbackTitle;

        return DarkScaffold(
          title: title,
          actions: [
            if (state is WorkshopDetailLoaded)
              IconButton(
                icon: Icon(
                  Icons.ios_share_rounded,
                  color: context.appColors.glowBlue,
                  size: 22,
                ),
                onPressed: () => shareText(
                  '${S.of(context)!.shareWorkshopIntro}\n${state.workshop.name}\nhttps://warshaeg.app',
                ),
              ),
          ],
          body: _buildBody(state),
        );
      },
    );
  }

  Widget _buildBody(WorkshopDetailState state) {
    if (state is WorkshopDetailLoading) return LoadingIndicator();
    if (state is WorkshopDetailError) {
      return Center(
        child: Text(
          state.message,
          style: TextStyle(color: context.appColors.error),
        ),
      );
    }
    if (state is WorkshopDetailLoaded) {
      return _buildLoaded(state.workshop);
    }
    return const SizedBox.shrink();
  }

  Widget _buildLoaded(WorkshopModel w) {
    return TirePullToRefresh(
      onRefresh: () =>
          context.read<WorkshopDetailCubit>().loadWorkshop(widget.workshopId),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverGallery(
              photos: w.photos,
              isPremium: w.isPremium == true,
              isFavorite: _isFavorite,
              onToggleFavorite: _toggleFavorite,
            ),
            const SizedBox(height: 20),
            EntranceFadeSlide(child: _Header(workshop: w)),
            const SizedBox(height: 14),
            EntranceFadeSlide(
              delay: const Duration(milliseconds: 60),
              child: _QuickActions(workshop: w),
            ),
            if ((w.description?.trim().isNotEmpty ?? false) ||
                (w.services?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 18),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 100),
                child: _AboutServicesCard(
                  description: w.description,
                  services: w.services,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const EntranceFadeSlide(
              delay: Duration(milliseconds: 140),
              child: _WorkshopPromotionsSection(),
            ),
            if (w.workingHours != null && w.workingHours!.isNotEmpty) ...[
              const SizedBox(height: 16),
              EntranceFadeSlide(
                delay: const Duration(milliseconds: 180),
                child: _SectionCard(
                  icon: Icons.schedule_rounded,
                  label: S.of(context)!.workingHoursLabel,
                  child: Column(
                    children: w.workingHours!
                        .map(
                          (h) => _WorkingHoursRow(
                            hours: h,
                            isLast: w.workingHours!.last == h,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            EntranceFadeSlide(
              delay: const Duration(milliseconds: 220),
              child: _SectionCard(
                icon: Icons.star_rounded,
                label: S.of(context)!.reviewsLabel,
                child: _ReviewsSection(
                  reviewsFuture: _reviewsFuture,
                  ratingAverage: w.ratingAverage,
                  reviewCount: w.reviewCount,
                ),
              ),
            ),
            const SizedBox(height: 32),
            EntranceFadeSlide(
              delay: const Duration(milliseconds: 260),
              child: _BookServiceButton(workshopId: w.id),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Promotions section ──────────────────────────────────────────────────────

/// Owner-managed promotions for this workshop, fetched via [AnnouncementCubit]
/// (provided scoped to this workshop's id by the route). Renders nothing while
/// there are no active promotions, matching the dashboard's PromotionsSection
/// convention of not fabricating placeholder content.
class _WorkshopPromotionsSection extends StatelessWidget {
  const _WorkshopPromotionsSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnnouncementCubit, AnnouncementState>(
      builder: (context, state) {
        if (state is AnnouncementLoading || state is AnnouncementInitial) {
          return const SkeletonBox(width: double.infinity, height: 120);
        }
        if (state is! AnnouncementLoaded || state.promotions.isEmpty) {
          return const SizedBox.shrink();
        }

        return _SectionCard(
          icon: Icons.campaign_rounded,
          label: S.of(context)!.promotionsOffersLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: state.promotions
                .map((promo) => _PromotionTile(promotion: promo))
                .toList(),
          ),
        );
      },
    );
  }
}

class _PromotionTile extends StatelessWidget {
  final AnnouncementModel promotion;

  const _PromotionTile({required this.promotion});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            promotion.title,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            promotion.body,
            style: TextStyle(
              color: context.appColors.textMuted,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (promotion.validUntil != null) ...[
            SizedBox(height: 4),
            Text(
              S
                  .of(context)!
                  .validUntilDate(
                    DateFormat.yMMMd().format(promotion.validUntil!),
                  ),
              style: TextStyle(
                color: context.appColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Cover gallery ────────────────────────────────────────────────────────────

class _CoverGallery extends StatefulWidget {
  final List<String>? photos;
  final bool isPremium;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const _CoverGallery({
    required this.photos,
    required this.isPremium,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<_CoverGallery> createState() => _CoverGalleryState();
}

class _CoverGalleryState extends State<_CoverGallery> {
  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos ?? const [];

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photos.isEmpty)
              const _CoverFallback()
            else
              PageView.builder(
                controller: _pageController,
                itemCount: photos.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => CachedNetworkImage(
                  imageUrl: photos[i],
                  fit: BoxFit.cover,
                  memCacheWidth: 800,
                  memCacheHeight: 400,
                  placeholder: (_, _) => SkeletonBox(
                    width: double.infinity,
                    height: 200,
                    radius: 0,
                  ),
                  errorWidget: (_, _, _) => const _CoverFallback(),
                ),
              ),
            if (photos.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    photos.length,
                    (i) => AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      margin: EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? context.appColors.textPrimary
                            : context.appColors.textPrimary.withValues(
                                alpha: 0.4,
                              ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.isPremium)
              Positioned(top: 12, left: 12, child: _PremiumBadge()),
            Positioned(
              top: 12,
              right: 12,
              child: PressScale(
                onTap: widget.onToggleFavorite,
                scaleTo: 0.8,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: widget.isFavorite
                        ? context.appColors.error
                        : context.appColors.textPrimary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverFallback extends StatelessWidget {
  const _CoverFallback();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF111827), context.appColors.glowBlue],
        ),
      ),
      child: Icon(
        Icons.store_rounded,
        size: 64,
        color: Colors.white.withValues(alpha: 0.54),
      ),
    );
  }
}

class _PremiumBadge extends StatelessWidget {
  const _PremiumBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.appColors.glowBlue,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_rounded,
            size: 14,
            color: context.appColors.textPrimary,
          ),
          SizedBox(width: 4),
          Text(
            S.of(context)!.premiumLabel,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final WorkshopModel workshop;

  const _Header({required this.workshop});

  @override
  Widget build(BuildContext context) {
    final w = workshop;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                w.name,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: w.isOpen
                    ? context.appColors.success.withValues(alpha: 0.13)
                    : context.appColors.error.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                w.isOpen ? S.of(context)!.open : S.of(context)!.closed,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: w.isOpen
                      ? context.appColors.success
                      : context.appColors.error,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Row(
          children: [
            RatingStars(rating: w.ratingAverage, size: 16),
            SizedBox(width: 6),
            Text(
              S
                  .of(context)!
                  .ratingReviewsSummary(
                    w.ratingAverage.toStringAsFixed(1),
                    w.reviewCount,
                  ),
              style: TextStyle(
                fontSize: 14,
                color: context.appColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Quick actions (call / directions) ───────────────────────────────────────

class _QuickActions extends StatelessWidget {
  final WorkshopModel workshop;

  const _QuickActions({required this.workshop});

  @override
  Widget build(BuildContext context) {
    final hasPhone = (workshop.phoneNumbers ?? const []).isNotEmpty;
    final hasAddress = workshop.displayAddress != null;
    final hasMapsUrl = (workshop.mapsUrl?.trim().isNotEmpty ?? false);
    final hasDirections = hasAddress || hasMapsUrl;
    if (!hasPhone && !hasDirections) return const SizedBox.shrink();

    return Row(
      children: [
        if (hasPhone)
          Expanded(
            child: _QuickActionButton(
              icon: Icons.call_rounded,
              label: S.of(context)!.callLabel,
              onTap: () =>
                  _callPhone(context, workshop.phoneNumbers!.first.number),
            ),
          ),
        if (hasPhone && hasDirections) const SizedBox(width: 12),
        if (hasDirections)
          Expanded(
            child: _QuickActionButton(
              icon: Icons.directions_rounded,
              label: S.of(context)!.directionsLabel,
              onTap: () => _openDirections(workshop),
            ),
          ),
      ],
    );
  }

  Future<void> _callPhone(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context)!.unableToPlaceCall)));
  }

  Future<void> _openDirections(WorkshopModel w) async {
    final mapsUrl = w.mapsUrl?.trim();
    final uri = mapsUrl != null && mapsUrl.isNotEmpty
        ? Uri.parse(mapsUrl)
        : w.latitude != null && w.longitude != null
        ? Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=${w.latitude},${w.longitude}',
          )
        : Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(w.displayAddress!)}',
          );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scaleTo: 0.96,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: context.appColors.card.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.appColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: context.appColors.glowBlue),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared section card ─────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(icon: icon, label: label),
          SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: context.appColors.glowBlue),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: context.appColors.textTertiary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

// ── Merged about + services card ────────────────────────────────────────────

class _AboutServicesCard extends StatelessWidget {
  final String? description;
  final List<String>? services;

  const _AboutServicesCard({required this.description, required this.services});

  /// Collapses the workshop's granular selected services down to their
  /// broad categories (AC, Brakes, etc.) for customer-facing display — the
  /// workshop owner picks whole categories, so customers shouldn't see the
  /// individual service names underneath.
  List<String> _categoryLabels(LookupState lookup) {
    final names = services ?? const [];
    if (lookup.services.isEmpty) return names;

    final labels = <String>{};
    for (final name in names) {
      final match = lookup.services.cast<ServiceModel?>().firstWhere(
        (s) => s?.name == name,
        orElse: () => null,
      );
      labels.add(match?.categoryName ?? name);
    }
    return labels.toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasDescription = description?.trim().isNotEmpty ?? false;
    final hasServices = services?.isNotEmpty ?? false;

    return BlocBuilder<LookupCubit, LookupState>(
      bloc: sl<LookupCubit>(),
      builder: (context, lookup) {
        final categoryLabels = _categoryLabels(lookup);
        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasDescription) ...[
                _SectionLabel(
                  icon: Icons.info_outline_rounded,
                  label: S.of(context)!.aboutLabel,
                ),
                SizedBox(height: 10),
                Text(
                  description!,
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
              if (hasDescription && hasServices) ...[
                SizedBox(height: 18),
                Divider(
                  height: 1,
                  color: context.appColors.border.withValues(alpha: 0.5),
                ),
                SizedBox(height: 18),
              ],
              if (hasServices) ...[
                _SectionLabel(
                  icon: Icons.build_rounded,
                  label: S.of(context)!.services.toUpperCase(),
                ),
                SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categoryLabels
                      .map((s) => _ServiceChip(label: s))
                      .toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ServiceChip extends StatelessWidget {
  final String label;

  const _ServiceChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: context.appColors.glowBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: context.appColors.glowBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: context.appColors.glowBlue,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Working hours ────────────────────────────────────────────────────────────

class _WorkingHoursRow extends StatelessWidget {
  final WorkingHoursModel hours;
  final bool isLast;

  const _WorkingHoursRow({required this.hours, required this.isLast});

  // Backend stores DayOfWeek using .NET's System.DayOfWeek (Sunday = 0),
  // while Dart's DateTime.weekday uses Monday = 1..Sunday = 7.
  bool get _isToday => hours.dayOfWeek == DateTime.now().weekday % 7;

  @override
  Widget build(BuildContext context) {
    final today = _isToday;
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          margin: EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: today
                ? context.appColors.glowBlue.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: today
                        ? context.appColors.glowBlue
                        : context.appColors.textTertiary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    hours.dayName ?? S.of(context)!.dayPrefix(hours.dayOfWeek),
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 14,
                      fontWeight: today ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
              Text(
                hours.isClosed
                    ? S.of(context)!.closed
                    : '${hours.openTime ?? ''} – ${hours.closeTime ?? ''}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: hours.isClosed
                      ? context.appColors.error
                      : context.appColors.success,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: context.appColors.border.withValues(alpha: 0.5),
          ),
      ],
    );
  }
}

// ── Reviews ──────────────────────────────────────────────────────────────────

class _ReviewsSection extends StatelessWidget {
  final Future<List<ReviewModel>> reviewsFuture;
  final double ratingAverage;
  final int reviewCount;

  const _ReviewsSection({
    required this.reviewsFuture,
    required this.ratingAverage,
    required this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ReviewModel>>(
      future: reviewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Column(
            children: [
              SkeletonBox(width: double.infinity, height: 56),
              SizedBox(height: 8),
              SkeletonBox(width: double.infinity, height: 56),
            ],
          );
        }

        final reviews = snapshot.data ?? [];
        if (reviews.isEmpty) {
          return Text(
            S.of(context)!.noReviewsYet,
            style: TextStyle(color: context.appColors.textMuted, fontSize: 13),
          );
        }

        final shown = reviews.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final review in shown) ...[
              _ReviewTile(review: review),
              if (review != shown.last) SizedBox(height: 14),
            ],
            if (reviewCount > shown.length) ...[
              SizedBox(height: 10),
              Text(
                S.of(context)!.andMoreReviews(reviewCount - shown.length),
                style: TextStyle(
                  color: context.appColors.textTertiary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;

  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final name = review.customerName?.trim().isNotEmpty == true
        ? review.customerName!
        : S.of(context)!.customerFallback;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: context.appColors.glowBlue.withValues(alpha: 0.15),
          child: Text(
            name.characters.first.toUpperCase(),
            style: TextStyle(
              color: context.appColors.glowBlue,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    DateFormat('MMM d').format(review.createdAt),
                    style: TextStyle(
                      color: context.appColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2),
              RatingStars(rating: review.rating.toDouble(), size: 13),
              if (review.comment != null && review.comment!.isNotEmpty) ...[
                SizedBox(height: 4),
                Text(
                  review.comment!,
                  style: TextStyle(
                    color: context.appColors.textMuted,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── Book service button ─────────────────────────────────────────────────────

class _BookServiceButton extends StatelessWidget {
  final String workshopId;

  const _BookServiceButton({required this.workshopId});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: () => BookingLaunchGuard.start(context, workshopId),
      scaleTo: 0.97,
      child: Container(
        width: double.infinity,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.appColors.glowBlue,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: context.appColors.glowBlue.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Text(
          S.of(context)!.bookAService,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: context.appColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
