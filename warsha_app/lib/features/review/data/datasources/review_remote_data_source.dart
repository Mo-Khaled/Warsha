import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/review/data/models/create_review_request_model.dart';
import 'package:warsha_app/features/review/data/models/review_model.dart';

abstract class ReviewRemoteDataSource {
  Future<ReviewModel> createReview(CreateReviewRequestModel request);
  Future<ReviewModel> getReview(String id);
  Future<List<ReviewModel>> getMyReviews();
  Future<List<ReviewModel>> getWorkshopReviews(String workshopId);
  Future<void> replyToReview(String id, String content);
}

class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final DioClient _dioClient;

  ReviewRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<ReviewModel> createReview(CreateReviewRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.reviews,
      data: request.toJson(),
    );
    return ReviewModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ReviewModel> getReview(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.review(id));
    return ReviewModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<ReviewModel>> getMyReviews() async {
    final response = await _dioClient.dio.get(ApiConstants.myReviews);
    return (response.data as List)
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ReviewModel>> getWorkshopReviews(String workshopId) async {
    final response =
        await _dioClient.dio.get(ApiConstants.workshopReviews(workshopId));
    return (response.data as List)
        .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> replyToReview(String id, String content) async {
    await _dioClient.dio.post(
      ApiConstants.reviewReply(id),
      data: {'content': content},
    );
  }
}
