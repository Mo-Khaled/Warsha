import 'package:json_annotation/json_annotation.dart';

part 'workshop_announcement_request_model.g.dart';

@JsonSerializable()
class WorkshopAnnouncementRequestModel {
  final String title;
  final String body;
  final DateTime? validUntil;
  final bool isActive;
  final int displayOrder;

  const WorkshopAnnouncementRequestModel({
    required this.title,
    required this.body,
    this.validUntil,
    this.isActive = true,
    this.displayOrder = 0,
  });

  factory WorkshopAnnouncementRequestModel.fromJson(
    Map<String, dynamic> json,
  ) => _$WorkshopAnnouncementRequestModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$WorkshopAnnouncementRequestModelToJson(this);
}
