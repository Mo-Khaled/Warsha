import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';

abstract class AiRemoteDataSource {
  Future<AiResponseModel> askAi(
    String question, {
    String? vehicleId,
    String? conversationId,
  });
  Future<List<AiConversationSummaryModel>> getConversations();
  Future<AiConversationModel> getConversation(String id);
  Future<void> deleteConversation(String id);
}

class AiRemoteDataSourceImpl implements AiRemoteDataSource {
  final DioClient _dioClient;

  AiRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<AiResponseModel> askAi(
    String question, {
    String? vehicleId,
    String? conversationId,
  }) async {
    final response = await _dioClient.dio.post(
      ApiConstants.aiAsk,
      data: {
        'question': question,
        'vehicleId': ?vehicleId,
        'conversationId': ?conversationId,
      },
    );
    return AiResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<AiConversationSummaryModel>> getConversations() async {
    final response = await _dioClient.dio.get(ApiConstants.aiConversations);
    return (response.data as List)
        .map(
          (e) => AiConversationSummaryModel.fromJson(e as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<AiConversationModel> getConversation(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.aiConversation(id));
    return AiConversationModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteConversation(String id) async {
    await _dioClient.dio.delete(ApiConstants.aiConversation(id));
  }
}
