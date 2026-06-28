import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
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
    final workshopId = workshopState is MyWorkshopLoaded ? workshopState.workshop.id : null;

    if (workshopId != null) {
      final reviewState = context.watch<ReviewCubit>().state;
      if (reviewState is ReviewInitial) {
        context.read<ReviewCubit>().loadWorkshopReviews(workshopId);
      }
    }

    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.reviews, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: BlocBuilder<ReviewCubit, ReviewState>(
        builder: (context, state) {
          if (state is ReviewLoading) return const LoadingIndicator();
          if (state is ReviewError) {
            return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          }
          if (state is ReviewListLoaded) {
            if (state.reviews.isEmpty) {
              return EmptyState(icon: Icons.star_outline, message: l10n.noReviews);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(24),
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFE5E7EB),
                child: const Icon(Icons.person, size: 18, color: Color(0xFF9CA3AF)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.review.customerName ?? 'Customer',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    RatingStars(rating: widget.review.rating.toDouble(), size: 12),
                  ],
                ),
              ),
              Text(timeago.format(widget.review.createdAt),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
            ],
          ),
          if (widget.review.comment != null) ...[
            const SizedBox(height: 8),
            Text(widget.review.comment!, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280), height: 1.5)),
          ],
          if (widget.review.reply != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.yourReply, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2563EB))),
                  const SizedBox(height: 4),
                  Text(widget.review.reply!.content, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                ],
              ),
            ),
          ],
          if (widget.review.reply == null) ...[
            const SizedBox(height: 8),
            if (!_showReplyField)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _showReplyField = true),
                  child: Text(l10n.reply, style: const TextStyle(fontSize: 13, color: Color(0xFF2563EB), fontWeight: FontWeight.w600)),
                ),
              )
            else ...[
              const SizedBox(height: 4),
              TextField(
                controller: _replyController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Write your reply...',
                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  contentPadding: const EdgeInsets.all(10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => setState(() => _showReplyField = false),
                    child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      final text = _replyController.text.trim();
                      if (text.isEmpty) return;
                      context.read<ReviewCubit>().replyToReview(widget.review.id, text, widget.workshopId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                    child: Text(l10n.send, style: const TextStyle(fontSize: 13, color: Colors.white)),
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
