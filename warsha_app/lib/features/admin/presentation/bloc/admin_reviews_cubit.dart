import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';
import 'package:warsha_app/features/review/data/repositories/review_repository.dart';

abstract class AdminReviewsState extends Equatable {
  const AdminReviewsState();
  @override
  List<Object?> get props => [];
}

class AdminReviewsInitial extends AdminReviewsState {}
class AdminReviewsLoading extends AdminReviewsState {}

class AdminReviewsLoaded extends AdminReviewsState {
  final List<ReviewModel> reviews;
  const AdminReviewsLoaded(this.reviews);
  @override
  List<Object?> get props => [reviews];
}

class AdminReviewsError extends AdminReviewsState {
  final String message;
  const AdminReviewsError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminReviewsCubit extends Cubit<AdminReviewsState> {
  final AdminRepository _adminRepository;
  final ReviewRepository _reviewRepository;

  AdminReviewsCubit({
    required AdminRepository adminRepository,
    required ReviewRepository reviewRepository,
  })  : _adminRepository = adminRepository,
        _reviewRepository = reviewRepository,
        super(AdminReviewsInitial());

  Future<void> loadReviews(String workshopId) async {
    emit(AdminReviewsLoading());
    final result = await _reviewRepository.getWorkshopReviews(workshopId);
    result.fold(
      (failure) => emit(AdminReviewsError(failure.message)),
      (reviews) => emit(AdminReviewsLoaded(reviews)),
    );
  }

  Future<void> deleteReview(String id, String workshopId) async {
    final result = await _adminRepository.deleteReview(id);
    await result.fold(
      (failure) async => emit(AdminReviewsError(failure.message)),
      (_) async => await loadReviews(workshopId),
    );
  }
}
