import 'package:json_annotation/json_annotation.dart';

part 'cancel_subscription_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class CancelSubscriptionRequestModel {
  final String? reason;

  const CancelSubscriptionRequestModel({this.reason});

  factory CancelSubscriptionRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CancelSubscriptionRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CancelSubscriptionRequestModelToJson(this);
}
