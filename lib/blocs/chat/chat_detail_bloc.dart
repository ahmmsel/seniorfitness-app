import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/chat.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/chat_pagination.dart';
import '../../data/services/chat_service.dart';
import '../../data/services/pusher_service.dart';

/// Events
abstract class ChatDetailEvent extends Equatable {
  const ChatDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadChatDetail extends ChatDetailEvent {
  final int chatId;
  final int page;
  final int perPage;

  const LoadChatDetail({
    required this.chatId,
    this.page = 1,
    this.perPage = 50,
  });

  @override
  List<Object> get props => [chatId, page, perPage];
}

class LoadMoreMessages extends ChatDetailEvent {
  final int chatId;

  const LoadMoreMessages(this.chatId);

  @override
  List<Object> get props => [chatId];
}

class SendMessage extends ChatDetailEvent {
  final int chatId;
  final String message;
  final Map<String, dynamic>? data;

  const SendMessage({required this.chatId, required this.message, this.data});

  @override
  List<Object?> get props => [chatId, message, data];
}

class MessageReceived extends ChatDetailEvent {
  final ChatMessage message;

  const MessageReceived(this.message);

  @override
  List<Object> get props => [message];
}

class MarkAsRead extends ChatDetailEvent {
  final int chatId;

  const MarkAsRead(this.chatId);

  @override
  List<Object> get props => [chatId];
}

// Event aliases for UI compatibility
class LoadChatMessages extends ChatDetailEvent {
  final int chatId;

  const LoadChatMessages(this.chatId);

  @override
  List<Object> get props => [chatId];
}

class MarkChatAsRead extends ChatDetailEvent {
  final int chatId;

  const MarkChatAsRead(this.chatId);

  @override
  List<Object> get props => [chatId];
}

/// States
abstract class ChatDetailState extends Equatable {
  const ChatDetailState();

  @override
  List<Object?> get props => [];

  /// Convenience getters for UI - subclasses can override
  List<ChatMessage>? get messages => null;
  bool get isLoadingMore => false;
}

class ChatDetailInitial extends ChatDetailState {}

class ChatDetailLoading extends ChatDetailState {}

class ChatDetailLoaded extends ChatDetailState {
  final Chat chat;
  @override
  final List<ChatMessage> messages;
  final ChatPagination pagination;
  final String pusherChannel;
  final Map<String, String> pusherEvents;
  @override
  final bool isLoadingMore;
  final bool isSending;

  const ChatDetailLoaded({
    required this.chat,
    required this.messages,
    required this.pagination,
    required this.pusherChannel,
    required this.pusherEvents,
    this.isLoadingMore = false,
    this.isSending = false,
  });

  @override
  List<Object> get props => [
    chat,
    messages,
    pagination,
    pusherChannel,
    pusherEvents,
    isLoadingMore,
    isSending,
  ];

  ChatDetailLoaded copyWith({
    Chat? chat,
    List<ChatMessage>? messages,
    ChatPagination? pagination,
    String? pusherChannel,
    Map<String, String>? pusherEvents,
    bool? isLoadingMore,
    bool? isSending,
  }) {
    return ChatDetailLoaded(
      chat: chat ?? this.chat,
      messages: messages ?? this.messages,
      pagination: pagination ?? this.pagination,
      pusherChannel: pusherChannel ?? this.pusherChannel,
      pusherEvents: pusherEvents ?? this.pusherEvents,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSending: isSending ?? this.isSending,
    );
  }
}

class ChatDetailError extends ChatDetailState {
  final String message;

  const ChatDetailError(this.message);

  @override
  List<Object> get props => [message];
}

class MessageSendError extends ChatDetailState {
  final String message;
  final ChatDetailLoaded previousState;

  const MessageSendError(this.message, this.previousState);

  @override
  List<Object> get props => [message, previousState];
}

class MessageSent extends ChatDetailState {
  final ChatDetailLoaded currentState;

  const MessageSent(this.currentState);

  @override
  List<Object> get props => [currentState];

  @override
  List<ChatMessage>? get messages => currentState.messages;

  @override
  bool get isLoadingMore => currentState.isLoadingMore;
}

class SendingMessage extends ChatDetailState {
  final ChatDetailLoaded previousState;

  const SendingMessage(this.previousState);

  @override
  List<Object> get props => [previousState];
}

/// Bloc
class ChatDetailBloc extends Bloc<ChatDetailEvent, ChatDetailState> {
  final ChatService _chatService;
  final PusherService _pusherService;

  ChatDetailBloc({
    required ChatService chatService,
    required PusherService pusherService,
  }) : _chatService = chatService,
       _pusherService = pusherService,
       super(ChatDetailInitial()) {
    on<LoadChatDetail>(_onLoadChatDetail);
    on<LoadMoreMessages>(_onLoadMoreMessages);
    on<SendMessage>(_onSendMessage);
    on<MessageReceived>(_onMessageReceived);
    on<MarkAsRead>(_onMarkAsRead);
    on<LoadChatMessages>(_onLoadChatMessages);
    on<MarkChatAsRead>(_onMarkChatAsRead);
  }

  Future<void> _onLoadChatDetail(
    LoadChatDetail event,
    Emitter<ChatDetailState> emit,
  ) async {
    try {
      emit(ChatDetailLoading());

      final response = await _chatService.getChatWithMessages(
        chatId: event.chatId,
        page: event.page,
        perPage: event.perPage,
      );

      debugPrint('📡 Pusher initialized: ${_pusherService.isInitialized}');
      debugPrint('📺 Channel to subscribe: ${response.pusherChannel}');
      debugPrint(
        '🎯 Event name: ${response.pusherEvents['new_message'] ?? 'message.sent'}',
      );
      debugPrint('🗂️ All pusher events: ${response.pusherEvents}');

      // Initialize Pusher if not already initialized
      if (!_pusherService.isInitialized) {
        debugPrint('⚠️ Pusher not initialized, fetching config...');
        try {
          // Get pusher config from chat list endpoint
          final chatListResponse = await _chatService.getChats();
          if (chatListResponse.pusherConfig.isValid) {
            debugPrint('🔧 Initializing Pusher with config...');
            await _pusherService.initialize(chatListResponse.pusherConfig);
            debugPrint('✅ Pusher initialized successfully');
          } else {
            debugPrint('❌ Invalid Pusher config received');
          }
        } catch (e) {
          debugPrint('❌ Failed to initialize Pusher: $e');
        }
      }

      // Subscribe to real-time updates for this chat
      if (_pusherService.isInitialized) {
        debugPrint('✅ Pusher is initialized, subscribing to channel...');
        await _pusherService.subscribeToChannel(response.pusherChannel);

        // Get current user ID for properly determining message ownership
        final currentUserId = await _chatService.getCurrentUserId();
        debugPrint('🔑 Current user ID for chat: $currentUserId');

        // Bind to message events
        final eventName =
            response.pusherEvents['new_message'] ?? 'message.sent';
        debugPrint(
          '🎪 Binding to event: $eventName on channel: ${response.pusherChannel}',
        );

        _pusherService.bindToEvent(
          channelName: response.pusherChannel,
          eventName: eventName,
          callback: (event) {
            debugPrint('🔔 Pusher event received on ${response.pusherChannel}');
            final message = event.toChatMessage(currentUserId: currentUserId);
            if (message != null) {
              debugPrint(
                '✉️ Parsed message: "${message.message}" from user ${message.sender.id}, isMine=${message.isMine}',
              );
              add(MessageReceived(message));
            } else {
              debugPrint('❌ Failed to parse message from Pusher event');
            }
          },
        );
        debugPrint('✅ Event binding complete');
      } else {
        debugPrint('⚠️ Pusher is NOT initialized, skipping subscription');
      }

      // Mark chat as read
      add(MarkAsRead(event.chatId));

      emit(
        ChatDetailLoaded(
          chat: response.chat,
          messages: response.messages,
          pagination: response.pagination,
          pusherChannel: response.pusherChannel,
          pusherEvents: response.pusherEvents,
        ),
      );
    } catch (e) {
      emit(ChatDetailError(e.toString()));
    }
  }

  Future<void> _onLoadMoreMessages(
    LoadMoreMessages event,
    Emitter<ChatDetailState> emit,
  ) async {
    if (state is! ChatDetailLoaded) return;

    final currentState = state as ChatDetailLoaded;
    if (!currentState.pagination.hasMorePages || currentState.isLoadingMore) {
      return;
    }

    try {
      emit(currentState.copyWith(isLoadingMore: true));

      final response = await _chatService.getChatWithMessages(
        chatId: event.chatId,
        page: currentState.pagination.currentPage + 1,
        perPage: currentState.pagination.perPage,
      );

      final allMessages = [...currentState.messages, ...response.messages];

      emit(
        currentState.copyWith(
          messages: allMessages,
          pagination: response.pagination,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
      emit(ChatDetailError(e.toString()));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatDetailState> emit,
  ) async {
    if (state is! ChatDetailLoaded) return;

    final currentState = state as ChatDetailLoaded;

    try {
      emit(currentState.copyWith(isSending: true));

      final response = await _chatService.sendMessage(
        chatId: event.chatId,
        message: event.message,
        data: event.data,
      );

      // Add the sent message to the list
      final updatedMessages = [response.message, ...currentState.messages];

      final newState = currentState.copyWith(
        messages: updatedMessages,
        isSending: false,
      );
      emit(MessageSent(newState));
      emit(newState);
    } catch (e) {
      emit(MessageSendError(e.toString(), currentState));
      emit(currentState.copyWith(isSending: false));
    }
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatDetailState> emit,
  ) {
    if (state is! ChatDetailLoaded) return;

    final currentState = state as ChatDetailLoaded;

    debugPrint(
      '📨 MessageReceived: isMine=${event.message.isMine}, message="${event.message.message}"',
    );

    // Don't add our own messages (they're already added when sent)
    if (event.message.isMine) {
      debugPrint('⏭️ Skipping own message (already added when sent)');
      return;
    }

    // Add new message to the beginning of the list
    final updatedMessages = [event.message, ...currentState.messages];

    debugPrint(
      '✅ Adding message to list. Total messages: ${updatedMessages.length}',
    );
    emit(currentState.copyWith(messages: updatedMessages));

    // Auto-mark as read if this chat is currently open
    add(MarkAsRead(currentState.chat.id));
  }

  Future<void> _onMarkAsRead(
    MarkAsRead event,
    Emitter<ChatDetailState> emit,
  ) async {
    try {
      await _chatService.markAsRead(event.chatId);
    } catch (e) {
      // Don't emit error for read status - it's not critical
      // Just log the error
      debugPrint('Error marking messages as read: $e');
    }
  }

  // Handler aliases for UI compatibility
  Future<void> _onLoadChatMessages(
    LoadChatMessages event,
    Emitter<ChatDetailState> emit,
  ) async {
    add(LoadChatDetail(chatId: event.chatId));
  }

  Future<void> _onMarkChatAsRead(
    MarkChatAsRead event,
    Emitter<ChatDetailState> emit,
  ) async {
    add(MarkAsRead(event.chatId));
  }

  @override
  Future<void> close() {
    // Clean up Pusher subscriptions
    if (state is ChatDetailLoaded) {
      final currentState = state as ChatDetailLoaded;
      _pusherService.unsubscribeFromChannel(currentState.pusherChannel);
    }
    return super.close();
  }
}
