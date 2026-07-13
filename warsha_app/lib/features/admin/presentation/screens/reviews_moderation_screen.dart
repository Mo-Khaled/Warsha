import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_reviews_cubit.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ReviewsModerationScreen extends StatelessWidget {
  const ReviewsModerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.reviewModeration,
      body: BlocBuilder<AdminReviewsCubit, AdminReviewsState>(
        builder: (context, state) {
          if (state is AdminReviewsLoading) return LoadingIndicator();
          if (state is AdminReviewsError) {
            return Center(
              child: Text(
                state.message,
                style: TextStyle(color: context.appColors.error),
              ),
            );
          }
          if (state is AdminReviewsLoaded) {
            if (state.reviews.isEmpty) {
              return EmptyState(
                icon: Icons.star_outline,
                message: l10n.noReviewsToModerate,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              itemCount: state.reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final review = state.reviews[index];
                return _ReviewCard(
                  review: review,
                  onDelete: () => context
                      .read<AdminReviewsCubit>()
                      .deleteReview(review.id, review.workshopId),
                );
              },
            );
          }
          return SizedBox.shrink();
        },
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  final VoidCallback onDelete;

  const _ReviewCard({required this.review, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.appColors.glowBlue.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: 18,
                  color: context.appColors.glowBlue,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.customerName ?? 'Customer',
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              RatingStars(rating: review.rating.toDouble(), size: 13),
            ],
          ),
          if (review.comment != null) ...[
            SizedBox(height: 10),
            Text(
              review.comment!,
              style: TextStyle(
                fontSize: 13,
                color: context.appColors.textMuted,
                height: 1.5,
              ),
            ),
          ],
          SizedBox(height: 12),
          Divider(height: 1, color: context.appColors.border.withValues(alpha: 0.5)),
          SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: context.appColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: context.appColors.error.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 14,
                      color: context.appColors.error,
                    ),
                    SizedBox(width: 4),
                    Text(
                      l10n.delete,
                      style: TextStyle(
                        color: context.appColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
