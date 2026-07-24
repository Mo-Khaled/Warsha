import 'package:json_annotation/json_annotation.dart';

part 'lookup_model.g.dart';

@JsonSerializable()
class LookupModel {
  final String id;
  final String name;

  // Populated only for brands; null for every other lookup type.
  final String? nameAr;

  // Populated only for brands (logo) and colors (swatch hex); null for
  // every other lookup type.
  final String? logoUrl;
  final String? hexValue;

  const LookupModel({
    required this.id,
    required this.name,
    this.nameAr,
    this.logoUrl,
    this.hexValue,
  });

  factory LookupModel.fromJson(Map<String, dynamic> json) =>
      _$LookupModelFromJson(json);

  Map<String, dynamic> toJson() => _$LookupModelToJson(this);
}

@JsonSerializable()
class VehicleModelLookup {
  final String id;
  final String brandId;
  final String name;
  final String? nameAr;
  final String? imageUrl;

  const VehicleModelLookup({
    required this.id,
    required this.brandId,
    required this.name,
    this.nameAr,
    this.imageUrl,
  });

  factory VehicleModelLookup.fromJson(Map<String, dynamic> json) =>
      _$VehicleModelLookupFromJson(json);

  Map<String, dynamic> toJson() => _$VehicleModelLookupToJson(this);
}

@JsonSerializable()
class ServiceModel {
  final String id;
  final String? categoryId;
  final String? categoryName;
  final String name;
  final String? description;
  final bool requiresMileage;

  const ServiceModel({
    required this.id,
    this.categoryId,
    this.categoryName,
    required this.name,
    this.description,
    this.requiresMileage = false,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) =>
      _$ServiceModelFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceModelToJson(this);
}
