import 'package:json_annotation/json_annotation.dart';

part 'my_subscription_model.g.dart';

// GET /Subscription/my returns one of two different shapes depending on
// whether the user has an active paid subscription: a full UserSubscriptionDto,
// or a bare `{ tier: "FREE", message }` object with none of the other fields.
// Every field but `tier` is nullable here so both shapes parse cleanly into
// the same model instead of the client having to branch on response shape.
@JsonSerializable()
class MySubscriptionModel {
  final String tier;
  final String? id;
  final String? planName;
  final String? billingCycle;
  final String? status;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? autoRenew;
  final String? gateway;
  final DateTime? createdAt;
  final String? message;

  const MySubscriptionModel({
    required this.tier,
    this.id,
    this.planName,
    this.billingCycle,
    this.status,
    this.startDate,
    this.endDate,
    this.autoRenew,
    this.gateway,
    this.createdAt,
    this.message,
  });

  bool get hasActiveSubscription => id != null && status == 'ACTIVE';

  factory MySubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$MySubscriptionModelFromJson(json);

  Map<String, dynamic> toJson() => _$MySubscriptionModelToJson(this);
}
