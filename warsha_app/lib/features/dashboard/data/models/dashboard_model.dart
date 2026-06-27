import 'package:json_annotation/json_annotation.dart';

part 'dashboard_model.g.dart';

@JsonSerializable()
class CustomerDashboardModel {
  final int vehicleCount;
  final int upcomingBookings;
  final int unreadNotifications;
  final int serviceReminders;

  const CustomerDashboardModel({
    required this.vehicleCount,
    required this.upcomingBookings,
    required this.unreadNotifications,
    required this.serviceReminders,
  });

  factory CustomerDashboardModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerDashboardModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerDashboardModelToJson(this);
}

@JsonSerializable()
class WorkshopDashboardModel {
  final int todayBookings;
  final int activeJobs;
  final int totalCustomers;
  final double ratingAverage;
  final int reviewCount;

  const WorkshopDashboardModel({
    required this.todayBookings,
    required this.activeJobs,
    required this.totalCustomers,
    required this.ratingAverage,
    required this.reviewCount,
  });

  factory WorkshopDashboardModel.fromJson(Map<String, dynamic> json) =>
      _$WorkshopDashboardModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkshopDashboardModelToJson(this);
}
