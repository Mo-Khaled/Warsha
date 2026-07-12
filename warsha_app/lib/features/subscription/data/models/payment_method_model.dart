import 'package:json_annotation/json_annotation.dart';

part 'payment_method_model.g.dart';

@JsonSerializable()
class PaymentMethodModel {
  final String id;
  final String gateway;
  final String? cardLast4;
  final String? cardBrand;
  final bool isDefault;

  const PaymentMethodModel({
    required this.id,
    required this.gateway,
    this.cardLast4,
    this.cardBrand,
    required this.isDefault,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentMethodModelToJson(this);
}
