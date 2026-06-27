import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';
import 'package:warsha_app/features/ai/data/repositories/ai_repository.dart';

abstract class AiConversationsState extends Equatable {
  const AiConversationsState();
  @override
  List<Object?> get props => [];
}

class AiConversationsInitial extends AiConversationsState {}
class AiConversationsLoading extends AiConversationsState {}

class AiConversationsLoaded extends AiConversationsState {
  final List<AiConversationSummaryModel> conversations;
  const AiConversationsLoaded(this.conversations);
  @override
  List<Object?> get props => [conversations];
}

class AiConversationsError extends AiConversationsState {
  final String message;
  const AiConversationsError(this.message);
  @override
  List<Object?> get props => [message];
}

class AiConversationsCubit extends Cubit<AiConversationsState> {
  final AiRepository _aiRepository;

  AiConversationsCubit({required AiRepository aiRepository})
      : _aiRepository = aiRepository,
        super(AiConversationsInitial());

  Future<void> loadConversations() async {
    emit(AiConversationsLoading());
    final result = await _aiRepository.getConversations();
    result.fold(
      (failure) => emit(AiConversationsError(failure.message)),
      (conversations) => emit(AiConversationsLoaded(conversations)),
    );
  }

  Future<void> deleteConversation(String id) async {
    final result = await _aiRepository.deleteConversation(id);
    await result.fold(
      (failure) async => emit(AiConversationsError(failure.message)),
      (_) async => await loadConversations(),
    );
  }
}
