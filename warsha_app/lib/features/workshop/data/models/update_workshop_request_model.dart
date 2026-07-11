import 'package:json_annotation/json_annotation.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_phone_number_model.dart';

part 'update_workshop_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateWorkshopRequestModel {
  final String? name;
  final String? description;
  final String? city;
  final String? street;
  final String? postalCode;
  final String? landmark;
  final String? mapsUrl;
  final double? latitude;
  final double? longitude;
  final List<WorkshopPhoneNumberModel>? phoneNumbers;
  final List<String>? brandIds;
  final bool? servesAllBrands;

  const UpdateWorkshopRequestModel({
    this.name,
    this.description,
    this.city,
    this.street,
    this.postalCode,
    this.landmark,
    this.mapsUrl,
    this.latitude,
    this.longitude,
    this.phoneNumbers,
    this.brandIds,
    this.servesAllBrands,
  });

  factory UpdateWorkshopRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateWorkshopRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateWorkshopRequestModelToJson(this);
}
