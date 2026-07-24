import 'package:json_annotation/json_annotation.dart';

part 'support_ticket_model.g.dart';

@JsonSerializable()
class SupportTicketModel {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String category;
  final String subject;
  final String message;
  final String status;
  final String? adminResponse;
  final DateTime? resolvedAt;
  final bool? customerConfirmedSolved;
  final int? satisfactionRating;
  final String? customerFeedback;
  final DateTime? customerFeedbackAt;
  final DateTime? reopenedAt;
  final DateTime createdAt;

  const SupportTicketModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.category,
    required this.subject,
    required this.message,
    required this.status,
    this.adminResponse,
    this.resolvedAt,
    this.customerConfirmedSolved,
    this.satisfactionRating,
    this.customerFeedback,
    this.customerFeedbackAt,
    this.reopenedAt,
    required this.createdAt,
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) =>
      _$SupportTicketModelFromJson(json);

  Map<String, dynamic> toJson() => _$SupportTicketModelToJson(this);
}
