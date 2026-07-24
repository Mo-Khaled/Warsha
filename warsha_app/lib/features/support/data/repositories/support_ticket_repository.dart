import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/support/data/datasources/support_ticket_remote_data_source.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';

class SupportTicketRepository with BaseRepository {
  final SupportTicketRemoteDataSource _remoteDataSource;

  SupportTicketRepository({
    required SupportTicketRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, SupportTicketModel>> createTicket({
    required String category,
    required String subject,
    required String message,
  }) => call(
    () => _remoteDataSource.createTicket(
      category: category,
      subject: subject,
      message: message,
    ),
  );

  Future<Either<Failure, List<SupportTicketModel>>> getMyTickets() =>
      call(() => _remoteDataSource.getMyTickets());

  Future<Either<Failure, SupportTicketModel>> getTicket(String id) =>
      call(() => _remoteDataSource.getTicket(id));

  Future<Either<Failure, SupportTicketModel>> submitResolutionFeedback(
    String id, {
    required bool isSolved,
    int? rating,
    String? comment,
  }) => call(
    () => _remoteDataSource.submitResolutionFeedback(
      id,
      isSolved: isSolved,
      rating: rating,
      comment: comment,
    ),
  );
}
