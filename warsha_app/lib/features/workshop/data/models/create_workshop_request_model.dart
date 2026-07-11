import 'package:json_annotation/json_annotation.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_phone_number_model.dart';

part 'create_workshop_request_model.g.dart';

@JsonSerializable()
class CreateWorkshopRequestModel {
  final String name;
  final String? description;
  final String? city;
  final String? street;
  final String? postalCode;
  final String? landmark;
  final String? mapsUrl;
  final double latitude;
  final double longitude;
  final List<String> serviceIds;
  final List<WorkshopPhoneNumberModel> phoneNumbers;
  final List<String> brandIds;
  final bool servesAllBrands;

  const CreateWorkshopRequestModel({
    required this.name,
    this.description,
    this.city,
    this.street,
    this.postalCode,
    this.landmark,
    this.mapsUrl,
    required this.latitude,
    required this.longitude,
    required this.serviceIds,
    required this.phoneNumbers,
    required this.brandIds,
    required this.servesAllBrands,
  });

  factory CreateWorkshopRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateWorkshopRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateWorkshopRequestModelToJson(this);
}
