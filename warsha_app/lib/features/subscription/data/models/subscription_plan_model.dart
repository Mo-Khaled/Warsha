import 'package:json_annotation/json_annotation.dart';

part 'subscription_plan_model.g.dart';

@JsonSerializable()
class SubscriptionPlanModel {
  final String id;
  final String name;
  final String? description;
  final String tier;
  final String targetRole;
  final double monthlyPriceEgp;
  final double yearlyPriceEgp;
  final double monthlyPriceUsd;
  final double yearlyPriceUsd;
  final List<String> features;

  // Store product identifiers used to query the live, store-localized price
  // and to purchase. Null until the matching product exists in App Store
  // Connect / Play Console â€” the price fields above are a fallback display
  // value only, never the source of truth for what's actually charged.
  final String? appleMonthlyProductId;
  final String? appleYearlyProductId;
  final String? googleMonthlyProductId;
  final String? googleYearlyProductId;

  const SubscriptionPlanModel({
    required this.id,
    required this.name,
    this.description,
    required this.tier,
    required this.targetRole,
    required this.monthlyPriceEgp,
    required this.yearlyPriceEgp,
    required this.monthlyPriceUsd,
    required this.yearlyPriceUsd,
    required this.features,
    this.appleMonthlyProductId,
    this.appleYearlyProductId,
    this.googleMonthlyProductId,
    this.googleYearlyProductId,
  });

  bool get isFree => monthlyPriceEgp == 0 && yearlyPriceEgp == 0;

  String? productId({required bool isApple, required bool isMonthly}) {
    if (isApple) return isMonthly ? appleMonthlyProductId : appleYearlyProductId;
    return isMonthly ? googleMonthlyProductId : googleYearlyProductId;
  }

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPlanModelFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionPlanModelToJson(this);
}
