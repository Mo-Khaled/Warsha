import 'package:json_annotation/json_annotation.dart';

part 'verify_purchase_request_model.g.dart';

// Deliberately carries no plan/product claim â€” the backend independently
// asks Apple/Google what the purchase token actually corresponds to and
// grants entitlement based on that, not on anything this client asserts.
@JsonSerializable()
class VerifyPurchaseRequestModel {
  final String platform;
  final String purchaseToken;

  const VerifyPurchaseRequestModel({
    required this.platform,
    required this.purchaseToken,
  });

  factory VerifyPurchaseRequestModel.fromJson(Map<String, dynamic> json) =>
      _$VerifyPurchaseRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$VerifyPurchaseRequestModelToJson(this);
}
