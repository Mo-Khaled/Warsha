import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';

abstract class SupportTicketRemoteDataSource {
  Future<SupportTicketModel> createTicket({
    required String category,
    required String subject,
    required String message,
  });
  Future<List<SupportTicketModel>> getMyTickets();
  Future<SupportTicketModel> getTicket(String id);
  Future<SupportTicketModel> submitResolutionFeedback(
    String id, {
    required bool isSolved,
    int? rating,
    String? comment,
  });
}

class SupportTicketRemoteDataSourceImpl
    implements SupportTicketRemoteDataSource {
  final DioClient _dioClient;

  SupportTicketRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<SupportTicketModel> createTicket({
    required String category,
    required String subject,
    required String message,
  }) async {
    final response = await _dioClient.dio.post(
      ApiConstants.supportTickets,
      data: {'category': category, 'subject': subject, 'message': message},
    );
    return SupportTicketModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<SupportTicketModel>> getMyTickets() async {
    final response = await _dioClient.dio.get(ApiConstants.supportTickets);
    return (response.data as List)
        .map((e) => SupportTicketModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SupportTicketModel> getTicket(String id) async {
    final response = await _dioClient.dio.get(
      '${ApiConstants.supportTickets}/$id',
    );
    return SupportTicketModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SupportTicketModel> submitResolutionFeedback(
    String id, {
    required bool isSolved,
    int? rating,
    String? comment,
  }) async {
    final response = await _dioClient.dio.post(
      '${ApiConstants.supportTickets}/$id/resolution-feedback',
      data: {
        'isSolved': isSolved,
        if (rating != null) 'rating': rating,
        if (comment?.trim().isNotEmpty ?? false) 'comment': comment!.trim(),
      },
    );
    return SupportTicketModel.fromJson(response.data as Map<String, dynamic>);
  }
}
