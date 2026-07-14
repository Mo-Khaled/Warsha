import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:warsha_app/core/theme/app_colors.dart';
import 'package:warsha_app/core/widgets/app_button.dart';
import 'package:warsha_app/core/widgets/dark_scaffold.dart';
import 'package:warsha_app/features/review/data/models/create_review_request_model.dart';
import 'package:warsha_app/features/review/domain/use_cases/validate_review_use_case.dart';
import 'package:warsha_app/features/review/presentation/bloc/review_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';

class WriteReviewScreen extends StatefulWidget {
  const WriteReviewScreen({super.key});

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final _commentController = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context)!;
    return BlocListener<ReviewCubit, ReviewState>(
      listener: (context, state) {
        if (state is ReviewSubmitted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.reviewSubmitted),
              backgroundColor: context.appColors.success,
            ),
          );
          context.pop();
        } else if (state is ReviewError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: context.appColors.error,
            ),
          );
        }
      },
      child: DarkScaffold(
        title: l10n.writeReview,
        body: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Star rating section ──────────────────────────────────
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: context.appColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.appColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.howWasYourExperience,
                      style: TextStyle(
                        color: context.appColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () => setState(() => _rating = index + 1),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(
                              index < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 44,
                              color: context.appColors.amber,
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 10),
                    Text(
                      _rating == 0
                          ? l10n.tapToRate
                          : _ratingLabel(l10n, _rating),
                      style: TextStyle(
                        fontSize: 14,
                        color: _rating == 0
                            ? context.appColors.textTertiary
                            : context.appColors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              // ── Comment ──────────────────────────────────────────────
              Text(
                l10n.commentOptional,
                style: TextStyle(
                  color: context.appColors.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 8),
              TextField(
                controller: _commentController,
                maxLines: 5,
                style: TextStyle(color: context.appColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: l10n.tellUsAboutExperience,
                  hintStyle: TextStyle(color: context.appColors.textDisabled),
                  filled: true,
                  fillColor: context.appColors.card,
                  contentPadding: EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: context.appColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: context.appColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: context.appColors.glowBlue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              BlocBuilder<ReviewCubit, ReviewState>(
                builder: (context, state) {
                  return AppButton(
                    text: l10n.submitReview,
                    onPressed:
                        state is ReviewLoading || _rating == 0 ? null : _onSubmit,
                    isLoading: state is ReviewLoading,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ratingLabel(S l10n, int rating) {
    switch (rating) {
      case 1:
        return l10n.ratingPoor;
      case 2:
        return l10n.ratingFair;
      case 3:
        return l10n.ratingGood;
      case 4:
        return l10n.ratingVeryGood;
      case 5:
        return l10n.ratingExcellent;
      default:
        return '$rating / 5';
    }
  }

  void _onSubmit() {
    final bookingId = GoRouterState.of(context).extra as String?;
    if (bookingId == null || bookingId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.missingBookingId),
          backgroundColor: context.appColors.error,
        ),
      );
      return;
    }

    final validate = ValidateReviewUseCase();
    final comment = _commentController.text.trim();
    final error = validate(
      rating: _rating,
      comment: comment.isEmpty ? null : comment,
    );
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: context.appColors.error),
      );
      return;
    }

    context.read<ReviewCubit>().createReview(
          CreateReviewRequestModel(
            bookingId: bookingId,
            rating: _rating,
            comment: comment.isEmpty ? null : comment,
          ),
        );
  }
}
