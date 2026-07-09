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
}

class SupportTicketRemoteDataSourceImpl implements SupportTicketRemoteDataSource {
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
}
