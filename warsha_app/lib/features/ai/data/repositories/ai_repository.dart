import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/ai/data/datasources/ai_remote_data_source.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';

class AiRepository with BaseRepository {
  final AiRemoteDataSource _remoteDataSource;

  AiRepository({required AiRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, AiResponseModel>> askAi(
    String question, {
    String? vehicleId,
    String? conversationId,
    String? uiLanguage,
  }) => call(
    () => _remoteDataSource.askAi(
      question,
      vehicleId: vehicleId,
      conversationId: conversationId,
      uiLanguage: uiLanguage,
    ),
  );

  Future<Either<Failure, List<AiConversationSummaryModel>>>
  getConversations() => call(() => _remoteDataSource.getConversations());

  Future<Either<Failure, AiConversationModel>> getConversation(String id) =>
      call(() => _remoteDataSource.getConversation(id));

  Future<Either<Failure, void>> deleteConversation(String id) =>
      call(() => _remoteDataSource.deleteConversation(id));
}
