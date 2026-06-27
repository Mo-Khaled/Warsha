import 'package:json_annotation/json_annotation.dart';

part 'create_review_request_model.g.dart';

@JsonSerializable()
class CreateReviewRequestModel {
  final String bookingId;
  final int rating;
  final String? comment;

  const CreateReviewRequestModel({
    required this.bookingId,
    required this.rating,
    this.comment,
  });

  factory CreateReviewRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateReviewRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateReviewRequestModelToJson(this);
}
