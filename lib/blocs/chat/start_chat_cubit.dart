import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/chat.dart';
import '../../data/services/chat_service.dart';

/// State
class StartChatState extends Equatable {
  final bool isLoading;
  final Chat? chat;
  final String? error;
  final bool isSuccess;

  const StartChatState({
    this.isLoading = false,
    this.chat,
    this.error,
    this.isSuccess = false,
  });

  @override
  List<Object?> get props => [isLoading, chat, error, isSuccess];

  StartChatState copyWith({
    bool? isLoading,
    Chat? chat,
    String? error,
    bool? isSuccess,
  }) {
    return StartChatState(
      isLoading: isLoading ?? this.isLoading,
      chat: chat ?? this.chat,
      error: error ?? this.error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

/// Cubit
class StartChatCubit extends Cubit<StartChatState> {
  final ChatService _chatService;

  StartChatCubit({required ChatService chatService})
    : _chatService = chatService,
      super(const StartChatState());

  Future<void> startChat({
    required int participantId,
    required String participantType,
  }) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final response = await _chatService.startChat(
        participantId: participantId,
        participantType: participantType,
      );

      emit(
        state.copyWith(isLoading: false, chat: response.chat, isSuccess: true),
      );
    } catch (e) {
      emit(
        state.copyWith(isLoading: false, error: e.toString(), isSuccess: false),
      );
    }
  }

  void reset() {
    emit(const StartChatState());
  }
}
