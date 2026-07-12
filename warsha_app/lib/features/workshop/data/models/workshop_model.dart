import 'package:json_annotation/json_annotation.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_branch_model.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_phone_number_model.dart';

part 'workshop_model.g.dart';

@JsonSerializable()
class WorkshopModel {
  final String id;
  final String ownerId;
  final String? ownerName;
  final String name;
  final String? description;
  final String? city;
  final String? street;
  final String? postalCode;
  final String? landmark;
  final String? mapsUrl;
  final List<WorkshopPhoneNumberModel>? phoneNumbers;
  final double? latitude;
  final double? longitude;
  final double ratingAverage;
  final int reviewCount;
  final String approvalStatus;
  final String? latestApprovalNotes;
  final bool isActive;
  final bool isOpen;
  final bool? isPremium;
  final bool? isFeatured;
  final List<String>? services;
  final List<String>? serviceIds;
  final List<String>? brands;
  final List<String>? brandIds;
  final bool? servesAllBrands;
  final List<String>? photos;
  final List<WorkingHoursModel>? workingHours;
  final List<WorkshopBranchModel>? branches;
  final DateTime createdAt;

  // Populated only by the "nearby" endpoint, to identify which location
  // (main address or a specific branch) actually matched the search.
  final double? distanceKm;
  final String? matchedBranchName;

  const WorkshopModel({
    required this.id,
    required this.ownerId,
    this.ownerName,
    required this.name,
    this.description,
    this.city,
    this.street,
    this.postalCode,
    this.landmark,
    this.mapsUrl,
    this.phoneNumbers,
    this.latitude,
    this.longitude,
    required this.ratingAverage,
    required this.reviewCount,
    required this.approvalStatus,
    this.latestApprovalNotes,
    required this.isActive,
    required this.isOpen,
    this.isPremium,
    this.isFeatured,
    this.services,
    this.serviceIds,
    this.brands,
    this.brandIds,
    this.servesAllBrands,
    this.photos,
    this.workingHours,
    this.branches,
    required this.createdAt,
    this.distanceKm,
    this.matchedBranchName,
  });

  /// Composed single-line address for map pins / cards that only need one line.
  String? get displayAddress {
    if (street != null && city != null) return '$street, $city';
    return street ?? city;
  }

  factory WorkshopModel.fromJson(Map<String, dynamic> json) =>
      _$WorkshopModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkshopModelToJson(this);
}
