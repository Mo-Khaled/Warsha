import 'package:json_annotation/json_annotation.dart';

part 'create_booking_request_model.g.dart';

@JsonSerializable()
class CreateBookingRequestModel {
  final String vehicleId;
  final String workshopId;
  final String serviceId;
  final String bookingDate;
  final String bookingTime;
  final String? notes;

  const CreateBookingRequestModel({
    required this.vehicleId,
    required this.workshopId,
    required this.serviceId,
    required this.bookingDate,
    required this.bookingTime,
    this.notes,
  });

  factory CreateBookingRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateBookingRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateBookingRequestModelToJson(this);
}
