import 'package:json_annotation/json_annotation.dart';

part 'job_model.g.dart';

@JsonSerializable()
class JobModel {
  final String id;
  final String bookingId;
  final String vehicleId;
  final String? vehicleInfo;
  final String customerId;
  final String? customerName;
  final String workshopId;
  final String status;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final List<JobNoteModel>? notes;
  final List<String>? photos;
  final DateTime createdAt;

  const JobModel({
    required this.id,
    required this.bookingId,
    required this.vehicleId,
    this.vehicleInfo,
    required this.customerId,
    this.customerName,
    required this.workshopId,
    required this.status,
    this.startedAt,
    this.completedAt,
    this.notes,
    this.photos,
    required this.createdAt,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) =>
      _$JobModelFromJson(json);

  Map<String, dynamic> toJson() => _$JobModelToJson(this);
}

@JsonSerializable()
class JobNoteModel {
  final String id;
  final String content;
  final DateTime createdAt;

  const JobNoteModel({
    required this.id,
    required this.content,
    required this.createdAt,
  });

  factory JobNoteModel.fromJson(Map<String, dynamic> json) =>
      _$JobNoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$JobNoteModelToJson(this);
}
