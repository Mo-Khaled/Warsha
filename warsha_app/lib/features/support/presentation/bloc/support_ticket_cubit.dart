import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/support/data/models/support_ticket_model.dart';
import 'package:warsha_app/features/support/data/repositories/support_ticket_repository.dart';

abstract class SupportTicketState extends Equatable {
  const SupportTicketState();
  @override
  List<Object?> get props => [];
}

class SupportTicketInitial extends SupportTicketState {}

class SupportTicketLoading extends SupportTicketState {}

class SupportTicketListLoaded extends SupportTicketState {
  final List<SupportTicketModel> tickets;
  const SupportTicketListLoaded(this.tickets);
  @override
  List<Object?> get props => [tickets];
}

class SupportTicketSubmitted extends SupportTicketState {
  final SupportTicketModel ticket;
  const SupportTicketSubmitted(this.ticket);
  @override
  List<Object?> get props => [ticket];
}

class SupportTicketError extends SupportTicketState {
  final String message;
  const SupportTicketError(this.message);
  @override
  List<Object?> get props => [message];
}

class SupportTicketCubit extends Cubit<SupportTicketState> {
  final SupportTicketRepository _supportTicketRepository;
  final DomainRefreshNotifier _refreshNotifier;

  SupportTicketCubit({
    required SupportTicketRepository supportTicketRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _supportTicketRepository = supportTicketRepository,
       _refreshNotifier = refreshNotifier,
       super(SupportTicketInitial());

  Future<void> loadMyTickets() async {
    emit(SupportTicketLoading());
    final result = await _supportTicketRepository.getMyTickets();
    result.fold(
      (failure) => emit(SupportTicketError(failure.message)),
      (tickets) => emit(SupportTicketListLoaded(tickets)),
    );
  }

  Future<void> submitTicket({
    required String category,
    required String subject,
    required String message,
  }) async {
    emit(SupportTicketLoading());
    final result = await _supportTicketRepository.createTicket(
      category: category,
      subject: subject,
      message: message,
    );
    result.fold((failure) => emit(SupportTicketError(failure.message)), (
      ticket,
    ) {
      _refreshNotifier.notify(RefreshDomain.support);
      emit(SupportTicketSubmitted(ticket));
    });
  }
}
