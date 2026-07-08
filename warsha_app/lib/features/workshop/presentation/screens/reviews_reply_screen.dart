import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/action_button.dart';
import 'package:warsha_app/core/widgets/animations/entrance_fade_slide.dart';
import 'package:warsha_app/core/widgets/app_text_field.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/error_view.dart';
import 'package:warsha_app/core/widgets/glass_card.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/loaders/tire_pull_to_refresh.dart';
import 'package:warsha_app/core/widgets/success_overlay.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/core/widgets/skeleton_loader.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';
import 'package:warsha_app/features/review/presentation/bloc/review_cubit.dart';
import 'package:warsha_app/features/workshop/presentation/bloc/my_workshop_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:timeago/timeago.dart' as timeago;

class ReviewsReplyScreen extends StatefulWidget {
  const ReviewsReplyScreen({super.key});

  @override
  State<ReviewsReplyScreen> createState() => _ReviewsReplyScreenState();
}

class _ReviewsReplyScreenState extends State<ReviewsReplyScreen> {
  @override
  void initState() {
    super.initState();
    // Load reviews once on mount — not in build() to avoid side-effect on rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final workshopState = context.read<MyWorkshopCubit>().state;
      final workshopId =
          workshopState is MyWorkshopLoaded ? workshopState.workshop.id : null;
      if (workshopId != null) {
        context.read<ReviewCubit>().loadWorkshopReviews(workshopId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    final workshopId = () {
      final s = context.read<MyWorkshopCubit>().state;
      return s is MyWorkshopLoaded ? s.workshop.id : '';
    }();

    return DarkScaffold(
      title: l10n.reviews,
      body: TirePullToRefresh(
        onRefresh: () async {
          if (workshopId.isNotEmpty) {
            context.read<ReviewCubit>().loadWorkshopReviews(workshopId);
          }
        },
        child: BlocBuilder<ReviewCubit, ReviewState>(
          builder: (context, state) {
          if (state is ReviewLoading || state is ReviewInitial) {
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, _) => const SkeletonListItem(),
            );
          }
          if (state is ReviewError) {
            return ErrorView(
              message: state.message,
              onRetry: workshopId.isNotEmpty
                  ? () => context
                      .read<ReviewCubit>()
                      .loadWorkshopReviews(workshopId)
                  : null,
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
              itemBuilder: (context, index) => EntranceFadeSlide(
                delay: Duration(milliseconds: 60 * index),
                child: _ReviewCard(
                  key: ValueKey(state.reviews[index].id),
                  review: state.reviews[index],
                  workshopId: workshopId,
                ),
              ),
            );
          }
          return const LoadingIndicator();
        },
        ),
      ),
    );
  }
}

class _ReviewCard extends StatefulWidget {
  final ReviewModel review;
  final String workshopId;

  const _ReviewCard({
    super.key,
    required this.review,
    required this.workshopId,
  });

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

  void _submitReply() {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;
    context.read<ReviewCubit>().replyToReview(
          widget.review.id,
          text,
          widget.workshopId,
        );
    setState(() => _showReplyField = false);
    _replyController.clear();
    SuccessOverlay.show(context, S.of(context)!.replySent);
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
                  color: AppColors.textTertiary,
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
                color: AppColors.textMuted,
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
                      color: AppColors.textMuted,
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
                child: ActionButton(
                  label: l10n.reply,
                  color: AppColors.glowBlue,
                  onTap: () => setState(() => _showReplyField = true),
                ),
              )
            else ...[
              const SizedBox(height: 4),
              AppTextField(
                controller: _replyController,
                hint: l10n.writeYourReply,
                maxLines: 2,
                textInputAction: TextInputAction.send,
                onFieldSubmitted: (_) => _submitReply(),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => setState(() => _showReplyField = false),
                    child: Text(
                      l10n.cancel,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 80,
                    child: ActionButton(
                      label: l10n.send,
                      color: AppColors.glowBlue,
                      onTap: _submitReply,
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
