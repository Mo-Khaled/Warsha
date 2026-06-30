import 'package:json_annotation/json_annotation.dart';

part 'create_vehicle_request_model.g.dart';

@JsonSerializable()
class CreateVehicleRequestModel {
  final String brandId;
  final String modelId;
  final int year;
  final String? plateNumber;
  final String? plateType;
  final String? colorId;
  final String? fuelTypeId;
  final String? transmissionTypeId;
  final int mileage;

  const CreateVehicleRequestModel({
    required this.brandId,
    required this.modelId,
    required this.year,
    this.plateNumber,
    this.plateType,
    this.colorId,
    this.fuelTypeId,
    this.transmissionTypeId,
    required this.mileage,
  });

  factory CreateVehicleRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateVehicleRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateVehicleRequestModelToJson(this);
}
