import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';
import 'package:warsha_app/features/ai/data/repositories/ai_repository.dart';

abstract class AiChatState extends Equatable {
  const AiChatState();
  @override
  List<Object?> get props => [];
}

class AiChatInitial extends AiChatState {}
class AiChatLoading extends AiChatState {}

class AiChatLoaded extends AiChatState {
  final AiConversationModel conversation;
  final bool isSending;
  const AiChatLoaded(this.conversation, {this.isSending = false});
  @override
  List<Object?> get props => [conversation, isSending];
}

class AiChatError extends AiChatState {
  final String message;
  const AiChatError(this.message);
  @override
  List<Object?> get props => [message];
}

class AiChatCubit extends Cubit<AiChatState> {
  final AiRepository _aiRepository;

  AiChatCubit({required AiRepository aiRepository})
      : _aiRepository = aiRepository,
        super(AiChatInitial());

  Future<void> loadConversation(String id) async {
    emit(AiChatLoading());
    final result = await _aiRepository.getConversation(id);
    result.fold(
      (failure) => emit(AiChatError(failure.message)),
      (conversation) => emit(AiChatLoaded(conversation)),
    );
  }

  Future<void> sendMessage(String question, {String? vehicleId}) async {
    final currentState = state;
    if (currentState is AiChatLoaded) {
      emit(AiChatLoaded(currentState.conversation, isSending: true));
    }

    final result =
        await _aiRepository.askAi(question, vehicleId: vehicleId);
    await result.fold(
      (failure) async => emit(AiChatError(failure.message)),
      (response) async =>
          await loadConversation(response.conversationId),
    );
  }
}
