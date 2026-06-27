import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/review/data/models/create_review_request_model.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';
import 'package:warsha_app/features/review/data/repositories/review_repository.dart';

abstract class ReviewState extends Equatable {
  const ReviewState();
  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {}
class ReviewLoading extends ReviewState {}

class ReviewListLoaded extends ReviewState {
  final List<ReviewModel> reviews;
  const ReviewListLoaded(this.reviews);
  @override
  List<Object?> get props => [reviews];
}

class ReviewSubmitted extends ReviewState {
  final ReviewModel review;
  const ReviewSubmitted(this.review);
  @override
  List<Object?> get props => [review];
}

class ReviewError extends ReviewState {
  final String message;
  const ReviewError(this.message);
  @override
  List<Object?> get props => [message];
}

class ReviewCubit extends Cubit<ReviewState> {
  final ReviewRepository _reviewRepository;

  ReviewCubit({required ReviewRepository reviewRepository})
      : _reviewRepository = reviewRepository,
        super(ReviewInitial());

  Future<void> loadMyReviews() async {
    emit(ReviewLoading());
    final result = await _reviewRepository.getMyReviews();
    result.fold(
      (failure) => emit(ReviewError(failure.message)),
      (reviews) => emit(ReviewListLoaded(reviews)),
    );
  }

  Future<void> loadWorkshopReviews(String workshopId) async {
    emit(ReviewLoading());
    final result = await _reviewRepository.getWorkshopReviews(workshopId);
    result.fold(
      (failure) => emit(ReviewError(failure.message)),
      (reviews) => emit(ReviewListLoaded(reviews)),
    );
  }

  Future<void> createReview(CreateReviewRequestModel request) async {
    emit(ReviewLoading());
    final result = await _reviewRepository.createReview(request);
    result.fold(
      (failure) => emit(ReviewError(failure.message)),
      (review) => emit(ReviewSubmitted(review)),
    );
  }

  Future<void> replyToReview(
      String reviewId, String content, String workshopId) async {
    final result = await _reviewRepository.replyToReview(reviewId, content);
    await result.fold(
      (failure) async => emit(ReviewError(failure.message)),
      (_) async => await loadWorkshopReviews(workshopId),
    );
  }
}
