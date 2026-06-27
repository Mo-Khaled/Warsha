import 'package:json_annotation/json_annotation.dart';

part 'create_workshop_request_model.g.dart';

@JsonSerializable()
class CreateWorkshopRequestModel {
  final String name;
  final String? description;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  final List<String> serviceIds;

  const CreateWorkshopRequestModel({
    required this.name,
    this.description,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.serviceIds,
  });

  factory CreateWorkshopRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateWorkshopRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateWorkshopRequestModelToJson(this);
}
