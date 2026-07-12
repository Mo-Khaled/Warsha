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
  });

  bool get isFree => monthlyPriceEgp == 0 && yearlyPriceEgp == 0;

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPlanModelFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionPlanModelToJson(this);
}
