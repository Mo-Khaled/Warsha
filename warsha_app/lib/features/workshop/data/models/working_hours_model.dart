import 'package:json_annotation/json_annotation.dart';

part 'working_hours_model.g.dart';

@JsonSerializable()
class WorkingHoursModel {
  final int dayOfWeek;
  final String? dayName;
  final bool isClosed;
  final String? openTime;
  final String? closeTime;

  const WorkingHoursModel({
    required this.dayOfWeek,
    this.dayName,
    required this.isClosed,
    this.openTime,
    this.closeTime,
  });

  factory WorkingHoursModel.fromJson(Map<String, dynamic> json) =>
      _$WorkingHoursModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkingHoursModelToJson(this);
}
