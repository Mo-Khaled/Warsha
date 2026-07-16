import 'package:json_annotation/json_annotation.dart';

part 'update_vehicle_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateVehicleRequestModel {
  final String? colorId;
  final String? transmissionTypeId;
  final int? mileage;

  // Only sent when the vehicle has no plate yet — see
  // AddEditVehicleScreen._canAddPlate. The backend enforces immutability
  // once a plate is set, regardless of what a client sends.
  final String? plateNumber;

  const UpdateVehicleRequestModel({
    this.colorId,
    this.transmissionTypeId,
    this.mileage,
    this.plateNumber,
  });

  factory UpdateVehicleRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateVehicleRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateVehicleRequestModelToJson(this);
}
