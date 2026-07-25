import 'package:json_annotation/json_annotation.dart';

part 'vehicle_model.g.dart';

@JsonSerializable()
class VehicleModel {
  final String id;
  final String ownerId;
  final String? brandId;
  final String? brandName;
  final String? brandNameAr;
  final String? modelId;
  final String? modelName;
  final String? modelNameAr;
  final int year;
  final String? plateNumber;
  final String? plateType;
  final String? colorId;
  final String? colorName;
  final String? colorNameAr;
  final String? colorHexValue;
  final String? transmissionTypeId;
  final String? transmissionTypeName;
  final int mileage;
  final String? imageUrl;
  final DateTime createdAt;

  const VehicleModel({
    required this.id,
    required this.ownerId,
    this.brandId,
    this.brandName,
    this.brandNameAr,
    this.modelId,
    this.modelName,
    this.modelNameAr,
    required this.year,
    this.plateNumber,
    this.plateType,
    this.colorId,
    this.colorName,
    this.colorNameAr,
    this.colorHexValue,
    this.transmissionTypeId,
    this.transmissionTypeName,
    required this.mileage,
    this.imageUrl,
    required this.createdAt,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleModelFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleModelToJson(this);
}
