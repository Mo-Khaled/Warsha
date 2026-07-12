import 'package:json_annotation/json_annotation.dart';

part 'workshop_branch_model.g.dart';

@JsonSerializable()
class WorkshopBranchModel {
  final String id;
  final String name;
  final String? city;
  final String? street;
  final String? postalCode;
  final String? landmark;
  final String? mapsUrl;
  final double? latitude;
  final double? longitude;
  final String? phoneNumber;
  final bool isActive;

  const WorkshopBranchModel({
    required this.id,
    required this.name,
    this.city,
    this.street,
    this.postalCode,
    this.landmark,
    this.mapsUrl,
    this.latitude,
    this.longitude,
    this.phoneNumber,
    required this.isActive,
  });

  String? get displayAddress {
    if (street != null && city != null) return '$street, $city';
    return street ?? city;
  }

  factory WorkshopBranchModel.fromJson(Map<String, dynamic> json) =>
      _$WorkshopBranchModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkshopBranchModelToJson(this);
}

@JsonSerializable(includeIfNull: false)
class CreateWorkshopBranchRequestModel {
  final String name;
  final String? city;
  final String? street;
  final String? postalCode;
  final String? landmark;
  final String? mapsUrl;
  final double? latitude;
  final double? longitude;
  final String? phoneNumber;

  const CreateWorkshopBranchRequestModel({
    required this.name,
    this.city,
    this.street,
    this.postalCode,
    this.landmark,
    this.mapsUrl,
    this.latitude,
    this.longitude,
    this.phoneNumber,
  });

  factory CreateWorkshopBranchRequestModel.fromJson(
          Map<String, dynamic> json) =>
      _$CreateWorkshopBranchRequestModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateWorkshopBranchRequestModelToJson(this);
}

@JsonSerializable(includeIfNull: false)
class UpdateWorkshopBranchRequestModel {
  final String? name;
  final String? city;
  final String? street;
  final String? postalCode;
  final String? landmark;
  final String? mapsUrl;
  final double? latitude;
  final double? longitude;
  final String? phoneNumber;
  final bool? isActive;

  const UpdateWorkshopBranchRequestModel({
    this.name,
    this.city,
    this.street,
    this.postalCode,
    this.landmark,
    this.mapsUrl,
    this.latitude,
    this.longitude,
    this.phoneNumber,
    this.isActive,
  });

  factory UpdateWorkshopBranchRequestModel.fromJson(
          Map<String, dynamic> json) =>
      _$UpdateWorkshopBranchRequestModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UpdateWorkshopBranchRequestModelToJson(this);
}
