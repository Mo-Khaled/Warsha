import 'package:json_annotation/json_annotation.dart';

part 'subscribe_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class SubscribeRequestModel {
  final String planId;
  final String billingCycle;
  final String gateway;
  final String? returnUrl;

  const SubscribeRequestModel({
    required this.planId,
    required this.billingCycle,
    required this.gateway,
    this.returnUrl,
  });

  factory SubscribeRequestModel.fromJson(Map<String, dynamic> json) =>
      _$SubscribeRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$SubscribeRequestModelToJson(this);
}
