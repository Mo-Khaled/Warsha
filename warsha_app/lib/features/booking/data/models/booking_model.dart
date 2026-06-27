import 'package:json_annotation/json_annotation.dart';

part 'booking_model.g.dart';

@JsonSerializable()
class BookingModel {
  final String id;
  final String customerId;
  final String? customerName;
  final String vehicleId;
  final String? vehicleInfo;
  final String workshopId;
  final String? workshopName;
  final String serviceId;
  final String? serviceName;
  final String bookingDate;
  final String? bookingTime;
  final String status;
  final String? notes;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.customerId,
    this.customerName,
    required this.vehicleId,
    this.vehicleInfo,
    required this.workshopId,
    this.workshopName,
    required this.serviceId,
    this.serviceName,
    required this.bookingDate,
    this.bookingTime,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookingModelToJson(this);
}
