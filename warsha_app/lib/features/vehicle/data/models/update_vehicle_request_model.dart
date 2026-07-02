import 'package:json_annotation/json_annotation.dart';

part 'update_vehicle_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateVehicleRequestModel {
  final String? colorId;
  final String? transmissionTypeId;
  final int? mileage;

  const UpdateVehicleRequestModel({
    this.colorId,
    this.transmissionTypeId,
    this.mileage,
  });

  factory UpdateVehicleRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateVehicleRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateVehicleRequestModelToJson(this);
}
