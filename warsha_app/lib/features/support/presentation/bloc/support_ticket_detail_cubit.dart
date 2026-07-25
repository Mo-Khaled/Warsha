import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';
import 'package:warsha_app/features/support/data/repositories/support_ticket_repository.dart';

sealed class SupportTicketDetailState extends Equatable {
  const SupportTicketDetailState();
  @override
  List<Object?> get props => [];
}

class SupportTicketDetailLoading extends SupportTicketDetailState {}

class SupportTicketDetailLoaded extends SupportTicketDetailState {
  final SupportTicketModel ticket;
  final bool isSubmitting;
  final String? feedbackError;
  const SupportTicketDetailLoaded(
    this.ticket, {
    this.isSubmitting = false,
    this.feedbackError,
  });
  @override
  List<Object?> get props => [ticket, isSubmitting, feedbackError];
}

class SupportTicketDetailError extends SupportTicketDetailState {
  final String message;
  const SupportTicketDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class SupportTicketDetailCubit extends Cubit<SupportTicketDetailState> {
  SupportTicketDetailCubit({
    required SupportTicketRepository supportTicketRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _repository = supportTicketRepository,
       _refreshNotifier = refreshNotifier,
       super(SupportTicketDetailLoading());

  final SupportTicketRepository _repository;
  final DomainRefreshNotifier _refreshNotifier;

  Future<void> load(String id) async {
    emit(SupportTicketDetailLoading());
    final result = await _repository.getTicket(id);
    result.fold(
      (failure) => emit(SupportTicketDetailError(failure.message)),
      (ticket) => emit(SupportTicketDetailLoaded(ticket)),
    );
  }

  Future<void> submitFeedback({
    required bool isSolved,
    int? rating,
    String? comment,
  }) async {
    final current = state;
    if (current is! SupportTicketDetailLoaded) return;
    emit(SupportTicketDetailLoaded(current.ticket, isSubmitting: true));
    final result = await _repository.submitResolutionFeedback(
      current.ticket.id,
      isSolved: isSolved,
      rating: rating,
      comment: comment,
    );
    result.fold(
      (failure) => emit(
        SupportTicketDetailLoaded(
          current.ticket,
          feedbackError: failure.message,
        ),
      ),
      (ticket) {
        _refreshNotifier.notify(RefreshDomain.support);
        emit(SupportTicketDetailLoaded(ticket));
      },
    );
  }
}
