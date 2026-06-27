import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/review/data/datasources/review_remote_data_source.dart';
import 'package:warsha_app/features/review/data/models/create_review_request_model.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';

class ReviewRepository with BaseRepository {
  final ReviewRemoteDataSource _remoteDataSource;

  ReviewRepository({required ReviewRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, ReviewModel>> createReview(
          CreateReviewRequestModel request) =>
      call(() => _remoteDataSource.createReview(request));

  Future<Either<Failure, ReviewModel>> getReview(String id) =>
      call(() => _remoteDataSource.getReview(id));

  Future<Either<Failure, List<ReviewModel>>> getMyReviews() =>
      call(() => _remoteDataSource.getMyReviews());

  Future<Either<Failure, List<ReviewModel>>> getWorkshopReviews(
          String workshopId) =>
      call(() => _remoteDataSource.getWorkshopReviews(workshopId));

  Future<Either<Failure, void>> replyToReview(String id, String content) =>
      call(() => _remoteDataSource.replyToReview(id, content));
}
