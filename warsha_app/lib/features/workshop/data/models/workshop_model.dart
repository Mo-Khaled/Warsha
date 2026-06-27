import 'package:json_annotation/json_annotation.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';

part 'workshop_model.g.dart';

@JsonSerializable()
class WorkshopModel {
  final String id;
  final String ownerId;
  final String? ownerName;
  final String name;
  final String? description;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;
  final double ratingAverage;
  final int reviewCount;
  final String approvalStatus;
  final bool isActive;
  final bool isOpen;
  final bool? isPremium;
  final bool? isFeatured;
  final List<String>? services;
  final List<String>? photos;
  final List<WorkingHoursModel>? workingHours;
  final DateTime createdAt;

  const WorkshopModel({
    required this.id,
    required this.ownerId,
    this.ownerName,
    required this.name,
    this.description,
    this.phone,
    this.address,
    this.latitude,
    this.longitude,
    required this.ratingAverage,
    required this.reviewCount,
    required this.approvalStatus,
    required this.isActive,
    required this.isOpen,
    this.isPremium,
    this.isFeatured,
    this.services,
    this.photos,
    this.workingHours,
    required this.createdAt,
  });

  factory WorkshopModel.fromJson(Map<String, dynamic> json) =>
      _$WorkshopModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkshopModelToJson(this);
}
