import 'package:json_annotation/json_annotation.dart';

part 'add_payment_method_response_model.g.dart';

@JsonSerializable()
class AddPaymentMethodResponseModel {
  final String setupUrl;
  final String sessionId;

  const AddPaymentMethodResponseModel({
    required this.setupUrl,
    required this.sessionId,
  });

  factory AddPaymentMethodResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AddPaymentMethodResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddPaymentMethodResponseModelToJson(this);
}
