import 'package:json_annotation/json_annotation.dart';

part 'feature_access_model.g.dart';

@JsonSerializable()
class FeatureAccessModel {
  final String tier;
  final bool canUseAiChat;
  final int remainingAiMessages;
  final bool canUploadPhotos;
  final bool hasPriorityListing;
  final bool hasAdvancedAnalytics;
  final bool canAddVehicle;
  final int maxVehicles;
  final bool canAcceptBooking;
  final int maxActiveBookings;
  final bool canExportData;
  final bool hasFeaturedBadge;

  const FeatureAccessModel({
    required this.tier,
    required this.canUseAiChat,
    required this.remainingAiMessages,
    required this.canUploadPhotos,
    required this.hasPriorityListing,
    required this.hasAdvancedAnalytics,
    required this.canAddVehicle,
    required this.maxVehicles,
    required this.canAcceptBooking,
    required this.maxActiveBookings,
    required this.canExportData,
    required this.hasFeaturedBadge,
  });

  factory FeatureAccessModel.fromJson(Map<String, dynamic> json) =>
      _$FeatureAccessModelFromJson(json);

  Map<String, dynamic> toJson() => _$FeatureAccessModelToJson(this);
}
