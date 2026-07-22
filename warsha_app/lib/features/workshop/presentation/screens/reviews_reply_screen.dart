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
  bool _reviewsRequested = false;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;

    final workshopId = () {
      final s = context.watch<MyWorkshopCubit>().state;
      return s is MyWorkshopLoaded ? s.workshop.id : '';
    }();

    // MyWorkshopCubit loads asynchronously; request reviews the first time
    // its workshop becomes available rather than once at mount.
    if (workshopId.isNotEmpty && !_reviewsRequested) {
      _reviewsRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ReviewCubit>().loadWorkshopReviews(workshopId);
      });
    }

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
          if (workshopId.isEmpty ||
              state is ReviewLoading ||
              state is ReviewInitial) {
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
                  color: context.appColors.secondary.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: 18,
                  color: context.appColors.secondary,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.review.customerName ?? 'Customer',
                      style: TextStyle(
                        color: context.appColors.textPrimary,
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
                timeago.format(widget.review.createdAt, locale: Localizations.localeOf(context).languageCode),
                style: TextStyle(
                  fontSize: 11,
                  color: context.appColors.textTertiary,
                ),
              ),
            ],
          ),
          // ── Comment ──────────────────────────────────────────────
          if (widget.review.comment != null) ...[
            SizedBox(height: 10),
            Text(
              widget.review.comment!,
              style: TextStyle(
                fontSize: 13,
                color: context.appColors.textMuted,
                height: 1.5,
              ),
            ),
          ],
          // ── Existing reply ───────────────────────────────────────
          if (widget.review.reply != null) ...[
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.appColors.secondary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.appColors.secondary.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.yourReply,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.appColors.secondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    widget.review.reply!.content,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.appColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
          // ── Reply form ───────────────────────────────────────────
          if (widget.review.reply == null) ...[
            SizedBox(height: 10),
            if (!_showReplyField)
              Align(
                alignment: Alignment.centerRight,
                child: ActionButton(
                  label: l10n.reply,
                  color: context.appColors.secondary,
                  onTap: () => setState(() => _showReplyField = true),
                ),
              )
            else ...[
              SizedBox(height: 4),
              AppTextField(
                controller: _replyController,
                hint: l10n.writeYourReply,
                maxLines: 2,
                textInputAction: TextInputAction.send,
                onFieldSubmitted: (_) => _submitReply(),
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => setState(() => _showReplyField = false),
                    child: Text(
                      l10n.cancel,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.appColors.textTertiary,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  SizedBox(
                    width: 80,
                    child: ActionButton(
                      label: l10n.send,
                      color: context.appColors.secondary,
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
