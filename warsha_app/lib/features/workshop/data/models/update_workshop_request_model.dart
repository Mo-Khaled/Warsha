import 'package:json_annotation/json_annotation.dart';

part 'update_workshop_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateWorkshopRequestModel {
  final String? name;
  final String? description;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;
  final List<String>? serviceIds;

  const UpdateWorkshopRequestModel({
    this.name,
    this.description,
    this.phone,
    this.address,
    this.latitude,
    this.longitude,
    this.serviceIds,
  });

  factory UpdateWorkshopRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateWorkshopRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateWorkshopRequestModelToJson(this);
}
