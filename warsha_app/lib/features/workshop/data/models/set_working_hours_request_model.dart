import 'package:json_annotation/json_annotation.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';

part 'set_working_hours_request_model.g.dart';

@JsonSerializable()
class SetWorkingHoursRequestModel {
  final List<WorkingHoursModel> workingHours;

  const SetWorkingHoursRequestModel({required this.workingHours});

  factory SetWorkingHoursRequestModel.fromJson(Map<String, dynamic> json) =>
      _$SetWorkingHoursRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$SetWorkingHoursRequestModelToJson(this);
}
