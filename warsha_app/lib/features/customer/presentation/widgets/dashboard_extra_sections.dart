import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/core/widgets/workshop_avatar.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';
import 'package:warsha_app/features/announcement/presentation/bloc/announcement_cubit.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/workshop_search_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

/// Featured workshop card for the Home dashboard, backed by real
/// [WorkshopModel] data (rating, review count, open/closed, premium badge —
/// all fields that exist on the model). Prefers a workshop flagged
/// `isFeatured`; falls back to the highest-rated one; renders nothing if no
/// workshops are available, rather than fabricating a placeholder.
class FeaturedWorkshopSection extends StatelessWidget {
  const FeaturedWorkshopSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WorkshopSearchCubit>(
      create: (_) => sl<WorkshopSearchCubit>()..search(),
      child: BlocBuilder<WorkshopSearchCubit, WorkshopSearchState>(
        builder: (context, state) {
          if (state is WorkshopSearchLoading ||
              state is WorkshopSearchInitial) {
            return const SkeletonCard(height: 132);
          }
          if (state is WorkshopSearchLoaded) {
            final workshop = _pickFeatured(state.workshops);
            if (workshop == null) return const SizedBox.shrink();
            return FeaturedWorkshopCard(workshop: workshop);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  WorkshopModel? _pickFeatured(List<WorkshopModel> workshops) {
    if (workshops.isEmpty) return null;
    final featured = workshops.where((w) => w.isFeatured == true);
    if (featured.isNotEmpty) return featured.first;
    final sorted = [...workshops]
      ..sort((a, b) => b.ratingAverage.compareTo(a.ratingAverage));
    return sorted.first;
  }
}

class FeaturedWorkshopCard extends StatelessWidget {
  final WorkshopModel workshop;

  const FeaturedWorkshopCard({super.key, required this.workshop});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      onTap: () => context.push('/customer/workshops/${workshop.id}'),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          WorkshopAvatar(
            name: workshop.name,
            photos: workshop.photos,
            size: 56,
            borderRadius: BorderRadius.circular(20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        workshop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.appColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (workshop.isPremium == true)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.verified_rounded,
                          color: context.appColors.glowBlue,
                          size: 16,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    RatingStars(rating: workshop.ratingAverage, size: 13),
                    const SizedBox(width: 6),
                    Text(
                      '(${workshop.reviewCount})',
                      style: TextStyle(
                        color: context.appColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: workshop.isOpen
                            ? context.appColors.success
                            : context.appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      workshop.isOpen ? l10n.open : l10n.closed,
                      style: TextStyle(
                        color: workshop.isOpen
                            ? context.appColors.success
                            : context.appColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.appColors.textTertiary,
          ),
        ],
      ),
    );
  }
}

/// Promotions & Offers carousel — driven by the admin-managed Announcement
/// API (type=PROMOTION). Renders nothing while there's no active promotion,
/// rather than fabricating placeholder content.
class PromotionsSection extends StatelessWidget {
  const PromotionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnnouncementCubit, AnnouncementState>(
      builder: (context, state) {
        if (state is AnnouncementLoading || state is AnnouncementInitial) {
          return const SkeletonCard(height: 132);
        }
        if (state is! AnnouncementLoaded || state.promotions.isEmpty) {
          return const SizedBox.shrink();
        }

        final promotions = state.promotions;
        return SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: promotions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final l10n = S.of(context)!;
              final promo = promotions[index];
              final accent = _promoAccent(context, promo);
              return SizedBox(
                width: 200,
                child: GlassCard(
                  onTap: () => _showPromoDetails(context, promo),
                  borderColor: accent.withValues(alpha: 0.35),
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 3, color: accent),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (promo.workshopName != null) ...[
                                    WorkshopAvatar(
                                      name: promo.workshopName!,
                                      size: 22,
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        promo.workshopName!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: context.appColors.textPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ] else
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent.withValues(alpha: 0.9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        l10n.offerLabel,
                                        style: TextStyle(
                                          // A near-solid chip needs its text
                                          // color picked for contrast against
                                          // the accent itself, not matched to
                                          // it — a light accent (common in
                                          // dark mode) with same-hue text
                                          // washes out unreadably.
                                          color:
                                              ThemeData.estimateBrightnessForColor(
                                                    accent,
                                                  ) ==
                                                  Brightness.dark
                                              ? Colors.white
                                              : Colors.black87,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                promo.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.appColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                              ),
                              if (promo.body.trim().isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  promo.body,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: context.appColors.textMuted,
                                    fontSize: 11,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                              const Spacer(),
                              if (promo.validUntil != null)
                                Text(
                                  DateFormat.yMMMd().format(promo.validUntil!),
                                  style: TextStyle(
                                    color: context.appColors.textTertiary,
                                    fontSize: 10,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Rotates through the palette so the row reads as lively/colorful rather
  // than every card sharing one flat accent — keyed off the promo's own id
  // so a given promo's color stays stable across rebuilds. Drawn only from
  // the app's own teal/orange brand family (no purple/amber, which have no
  // other role in the customer UI and read as off-brand here).
  Color _promoAccent(BuildContext context, AnnouncementModel promo) {
    final palette = [
      context.appColors.primary,
      context.appColors.secondary,
      context.appColors.glowBlue,
      context.appColors.primaryLight,
    ];
    return palette[promo.id.hashCode.abs() % palette.length];
  }

  void _showPromoDetails(BuildContext context, AnnouncementModel promo) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final l10n = S.of(sheetContext)!;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (promo.workshopName != null)
                  Row(
                    children: [
                      WorkshopAvatar(
                        name: promo.workshopName!,
                        size: 36,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          promo.workshopName!,
                          style: TextStyle(
                            color: sheetContext.appColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                Text(
                  promo.title,
                  style: TextStyle(
                    color: sheetContext.appColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (promo.body.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    promo.body,
                    style: TextStyle(
                      color: sheetContext.appColors.textMuted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
                if (promo.validUntil != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.validUntilDate(
                      DateFormat.yMMMd().format(promo.validUntil!),
                    ),
                    style: TextStyle(
                      color: sheetContext.appColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (promo.workshopId != null)
                  AppButton(
                    text: l10n.goToWorkshop,
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      context.push('/customer/workshops/${promo.workshopId}');
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Warsha News carousel — driven by the admin-managed Announcement API
/// (type=NEWS). Redesigned as horizontally-scrolling accent cards (matching
/// the visual weight of [PromotionsSection]) instead of a plain bulleted
/// list, and rendered near the top of the dashboard. Renders nothing when
/// there's no active news item.
class WarshaNewsSection extends StatelessWidget {
  const WarshaNewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnnouncementCubit, AnnouncementState>(
      builder: (context, state) {
        if (state is AnnouncementLoading || state is AnnouncementInitial) {
          return const SkeletonCard(height: 96);
        }
        if (state is! AnnouncementLoaded || state.news.isEmpty) {
          return const SizedBox.shrink();
        }

        final l10n = S.of(context)!;
        final news = state.news;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.campaign_rounded,
                  color: context.appColors.glowBlue,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.warshaNewsLabel,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: news.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = news[index];
                  return SizedBox(
                    width: 260,
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      borderColor: context.appColors.glowBlue.withValues(
                        alpha: 0.3,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.appColors.textMuted,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
