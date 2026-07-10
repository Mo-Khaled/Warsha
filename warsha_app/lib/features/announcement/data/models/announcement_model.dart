import 'package:json_annotation/json_annotation.dart';

part 'announcement_model.g.dart';

@JsonSerializable()
class AnnouncementModel {
  final String id;
  final String type;
  final String title;
  final String body;
  final String? workshopName;
  final String? workshopId;
  final DateTime? validUntil;
  final bool isActive;
  final int displayOrder;
  final DateTime createdAt;

  const AnnouncementModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.workshopName,
    this.workshopId,
    this.validUntil,
    required this.isActive,
    required this.displayOrder,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementModelFromJson(json);

  Map<String, dynamic> toJson() => _$AnnouncementModelToJson(this);
}
