import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/widgets/loading_indicator.dart';
import 'package:warsha_app/core/widgets/empty_state.dart';
import 'package:warsha_app/core/widgets/rating_stars.dart';
import 'package:warsha_app/features/admin/presentation/bloc/admin_reviews_cubit.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class ReviewsModerationScreen extends StatelessWidget {
  const ReviewsModerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0,
        title: Text(l10n.reviewModeration, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)), centerTitle: true),
      body: BlocBuilder<AdminReviewsCubit, AdminReviewsState>(
        builder: (context, state) {
          if (state is AdminReviewsLoading) return const LoadingIndicator();
          if (state is AdminReviewsError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          if (state is AdminReviewsLoaded) {
            if (state.reviews.isEmpty) return EmptyState(icon: Icons.star_outline, message: l10n.noReviewsToModerate);
            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: state.reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final review = state.reviews[index];
                return _ReviewCard(
                  review: review,
                  onDelete: () => context.read<AdminReviewsCubit>().deleteReview(review.id, review.workshopId),
                );
              },
            );
          }
          return const SizedBox.shrink();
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 3, offset: Offset(0, 1))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(review.customerName ?? 'Customer', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
          RatingStars(rating: review.rating.toDouble(), size: 12),
        ]),
        if (review.comment != null) ...[
          const SizedBox(height: 8),
          Text(review.comment!, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
        ],
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerRight,
          child: TextButton.icon(onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFEF4444)),
            label: Text(S.of(context)!.delete, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13)))),
      ]),
    );
  }
}
