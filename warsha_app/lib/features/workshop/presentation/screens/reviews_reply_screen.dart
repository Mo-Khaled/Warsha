import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';
import 'package:warsha_app/features/review/presentation/bloc/review_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:timeago/timeago.dart' as timeago;

class ReviewsReplyScreen extends StatelessWidget {
  const ReviewsReplyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final workshopState = context.watch<MyWorkshopCubit>().state;
    final workshopId =
        workshopState is MyWorkshopLoaded ? workshopState.workshop.id : null;

    if (workshopId != null) {
      final reviewState = context.watch<ReviewCubit>().state;
      if (reviewState is ReviewInitial) {
        context.read<ReviewCubit>().loadWorkshopReviews(workshopId);
      }
    }

    final l10n = S.of(context)!;
    return DarkScaffold(
      title: l10n.reviews,
      body: BlocBuilder<ReviewCubit, ReviewState>(
        builder: (context, state) {
          if (state is ReviewLoading) return const LoadingIndicator();
          if (state is ReviewError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: AppColors.error),
              ),
            );
          }
          if (state is ReviewListLoaded) {
            if (state.reviews.isEmpty) {
              return EmptyState(
                icon: Icons.star_outline,
                message: l10n.noReviews,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              itemCount: state.reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _ReviewCard(
                review: state.reviews[index],
                workshopId: workshopId ?? '',
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ReviewCard extends StatefulWidget {
  final ReviewModel review;
  final String workshopId;

  const _ReviewCard({required this.review, required this.workshopId});

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
  final _replyController = TextEditingController();
  bool _showReplyField = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Reviewer row ─────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.glowBlue.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 18,
                  color: AppColors.glowBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.review.customerName ?? 'Customer',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    RatingStars(
                      rating: widget.review.rating.toDouble(),
                      size: 12,
                    ),
                  ],
                ),
              ),
              Text(
                timeago.format(widget.review.createdAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          // ── Comment ──────────────────────────────────────────────
          if (widget.review.comment != null) ...[
            const SizedBox(height: 10),
            Text(
              widget.review.comment!,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF9CA3AF),
                height: 1.5,
              ),
            ),
          ],
          // ── Existing reply ───────────────────────────────────────
          if (widget.review.reply != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.glowBlue.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.glowBlue.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.yourReply,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.glowBlue,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.review.reply!.content,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
          ],
          // ── Reply form ───────────────────────────────────────────
          if (widget.review.reply == null) ...[
            const SizedBox(height: 10),
            if (!_showReplyField)
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => setState(() => _showReplyField = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.glowBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.glowBlue.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      l10n.reply,
                      style: const TextStyle(
                        color: AppColors.glowBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              const SizedBox(height: 4),
              TextField(
                controller: _replyController,
                maxLines: 2,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Write your reply...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF4B5563),
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: AppColors.darkBg,
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.darkBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.glowBlue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => setState(() => _showReplyField = false),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      final text = _replyController.text.trim();
                      if (text.isEmpty) return;
                      context.read<ReviewCubit>().replyToReview(
                            widget.review.id,
                            text,
                            widget.workshopId,
                          );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.glowBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.send,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
