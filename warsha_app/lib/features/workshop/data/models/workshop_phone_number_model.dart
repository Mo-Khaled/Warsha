import 'package:json_annotation/json_annotation.dart';

part 'workshop_phone_number_model.g.dart';

@JsonSerializable()
class WorkshopPhoneNumberModel {
  final String number;
  final String type;

  const WorkshopPhoneNumberModel({required this.number, required this.type});

  factory WorkshopPhoneNumberModel.fromJson(Map<String, dynamic> json) =>
      _$WorkshopPhoneNumberModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkshopPhoneNumberModelToJson(this);
}
