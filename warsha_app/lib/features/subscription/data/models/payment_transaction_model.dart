import 'package:json_annotation/json_annotation.dart';

part 'payment_transaction_model.g.dart';

@JsonSerializable()
class PaymentTransactionModel {
  final String id;
  final String gateway;
  final String gatewayTransactionId;
  final double amount;
  final String currency;
  final String status;
  final DateTime? paidAt;
  final DateTime createdAt;

  const PaymentTransactionModel({
    required this.id,
    required this.gateway,
    required this.gatewayTransactionId,
    required this.amount,
    required this.currency,
    required this.status,
    this.paidAt,
    required this.createdAt,
  });

  factory PaymentTransactionModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentTransactionModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentTransactionModelToJson(this);
}
