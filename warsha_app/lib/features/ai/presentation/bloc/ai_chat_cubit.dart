import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/features/ai/data/models/ai_models.dart';
import 'package:warsha_app/features/ai/data/repositories/ai_repository.dart';

abstract class AiChatState extends Equatable {
  const AiChatState();
  @override
  List<Object?> get props => [];
}

class AiChatInitial extends AiChatState {}

class AiChatLoading extends AiChatState {}

/// A new chat that hasn't sent its first message yet. Seeded locally
/// (no server call) once a vehicle has been chosen (or skipped for a
/// general question), so `/customer/ai/new` never has to load a
/// conversation that doesn't exist yet.
class AiChatDraft extends AiChatState {
  final String? vehicleId;
  final String? vehicleLabel;
  final bool isSending;
  final String? pendingQuestion;

  const AiChatDraft({
    this.vehicleId,
    this.vehicleLabel,
    this.isSending = false,
    this.pendingQuestion,
  });

  @override
  List<Object?> get props => [
    vehicleId,
    vehicleLabel,
    isSending,
    pendingQuestion,
  ];
}

class AiChatLoaded extends AiChatState {
  final AiConversationModel conversation;
  final bool isSending;
  final String? pendingQuestion;
  const AiChatLoaded(
    this.conversation, {
    this.isSending = false,
    this.pendingQuestion,
  });
  @override
  List<Object?> get props => [conversation, isSending, pendingQuestion];
}

class AiChatError extends AiChatState {
  final String message;
  final String? code;
  const AiChatError(this.message, {this.code});
  @override
  List<Object?> get props => [message, code];
}

class AiChatCubit extends Cubit<AiChatState> {
  final AiRepository _aiRepository;

  AiChatCubit({required AiRepository aiRepository})
    : _aiRepository = aiRepository,
      super(AiChatInitial());

  /// Starts a new, unsent chat scoped to [vehicleId] (or a general question
  /// when null). No server call happens until the first message is sent.
  void startDraft({String? vehicleId, String? vehicleLabel}) {
    emit(AiChatDraft(vehicleId: vehicleId, vehicleLabel: vehicleLabel));
  }

  /// Deletes the currently loaded conversation. Returns false without
  /// calling the server if there's nothing to delete yet (a draft that
  /// hasn't sent its first message).
  Future<bool> deleteConversation() async {
    final currentState = state;
    if (currentState is! AiChatLoaded) return false;
    final result = await _aiRepository.deleteConversation(
      currentState.conversation.id,
    );
    return result.fold((_) => false, (_) => true);
  }

  Future<void> loadConversation(String id) async {
    emit(AiChatLoading());
    final result = await _aiRepository.getConversation(id);
    result.fold(
      (failure) => emit(_toError(failure)),
      (conversation) => emit(AiChatLoaded(conversation)),
    );
  }

  Future<void> sendMessage(String question, {String? uiLanguage}) async {
    final currentState = state;
    String? vehicleId;
    String? conversationId;

    if (currentState is AiChatDraft) {
      emit(
        AiChatDraft(
          vehicleId: currentState.vehicleId,
          vehicleLabel: currentState.vehicleLabel,
          isSending: true,
          pendingQuestion: question,
        ),
      );
      vehicleId = currentState.vehicleId;
    } else if (currentState is AiChatLoaded) {
      emit(
        AiChatLoaded(
          currentState.conversation,
          isSending: true,
          pendingQuestion: question,
        ),
      );
      conversationId = currentState.conversation.id;
    } else {
      return;
    }

    final result = await _aiRepository.askAi(
      question,
      vehicleId: vehicleId,
      conversationId: conversationId,
      uiLanguage: uiLanguage,
    );
    await result.fold(
      (failure) async => emit(_toError(failure)),
      (response) async => await loadConversation(response.conversationId),
    );
  }

  AiChatError _toError(Failure failure) => AiChatError(
    failure.message,
    code: failure is ConflictFailure ? failure.code : null,
  );
}
