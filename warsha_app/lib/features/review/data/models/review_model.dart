import 'package:json_annotation/json_annotation.dart';

part 'review_model.g.dart';

@JsonSerializable()
class ReviewModel {
  final String id;
  final String bookingId;
  final String customerId;
  final String? customerName;
  final String workshopId;
  final int rating;
  final String? comment;
  final ReviewReplyModel? reply;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.bookingId,
    required this.customerId,
    this.customerName,
    required this.workshopId,
    required this.rating,
    this.comment,
    this.reply,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewModelToJson(this);
}

@JsonSerializable()
class ReviewReplyModel {
  final String id;
  final String content;
  final DateTime createdAt;

  const ReviewReplyModel({
    required this.id,
    required this.content,
    required this.createdAt,
  });

  factory ReviewReplyModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewReplyModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewReplyModelToJson(this);
}
