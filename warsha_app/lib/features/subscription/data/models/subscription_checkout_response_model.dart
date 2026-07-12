import 'package:json_annotation/json_annotation.dart';

part 'subscription_checkout_response_model.g.dart';

@JsonSerializable()
class SubscriptionCheckoutResponseModel {
  final String paymentUrl;
  final String transactionId;
  final String gateway;

  const SubscriptionCheckoutResponseModel({
    required this.paymentUrl,
    required this.transactionId,
    required this.gateway,
  });

  factory SubscriptionCheckoutResponseModel.fromJson(
    Map<String, dynamic> json,
  ) => _$SubscriptionCheckoutResponseModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$SubscriptionCheckoutResponseModelToJson(this);
}
