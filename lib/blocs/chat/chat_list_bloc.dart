import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/chat.dart';
import '../../data/models/pusher_config.dart';
import '../../data/services/chat_service.dart';
import '../../data/services/pusher_service.dart';
import '../../core/constants/pusher_constants.dart';

/// Events
abstract class ChatListEvent extends Equatable {
  const ChatListEvent();

  @override
  List<Object?> get props => [];
}

class LoadChats extends ChatListEvent {}

class RefreshChats extends ChatListEvent {}

class ChatUpdated extends ChatListEvent {
  final Chat chat;

  const ChatUpdated(this.chat);

  @override
  List<Object> get props => [chat];
}

class ChatMessageReceived extends ChatListEvent {
  final int chatId;
  final String lastMessage;
  final DateTime timestamp;

  const ChatMessageReceived({
    required this.chatId,
    required this.lastMessage,
    required this.timestamp,
  });

  @override
  List<Object> get props => [chatId, lastMessage, timestamp];
}

/// States
abstract class ChatListState extends Equatable {
  const ChatListState();

  @override
  List<Object?> get props => [];
}

class ChatListInitial extends ChatListState {}

class ChatListLoading extends ChatListState {}

class ChatListLoaded extends ChatListState {
  final List<Chat> chats;
  final PusherConfig pusherConfig;

  const ChatListLoaded({required this.chats, required this.pusherConfig});

  @override
  List<Object> get props => [chats, pusherConfig];
}

class ChatListError extends ChatListState {
  final String message;

  const ChatListError(this.message);

  @override
  List<Object> get props => [message];
}

/// Bloc
class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ChatService _chatService;
  final PusherService _pusherService;
  final Set<String> _subscribedChannels = {};

  ChatListBloc({
    required ChatService chatService,
    required PusherService pusherService,
  }) : _chatService = chatService,
       _pusherService = pusherService,
       super(ChatListInitial()) {
    on<LoadChats>(_onLoadChats);
    on<RefreshChats>(_onRefreshChats);
    on<ChatUpdated>(_onChatUpdated);
    on<ChatMessageReceived>(_onChatMessageReceived);
  }

  @override
  Future<void> close() async {
    // Unsubscribe from channels we subscribed to
    for (final channel in _subscribedChannels) {
      try {
        await _pusherService.unsubscribeFromChannel(channel);
      } catch (_) {}
    }
    _subscribedChannels.clear();
    return super.close();
  }

  Future<void> _onLoadChats(
    LoadChats event,
    Emitter<ChatListState> emit,
  ) async {
    try {
      if (state is! ChatListLoaded) {
        emit(ChatListLoading());
      }

      final response = await _chatService.getChats();

      // Initialize Pusher if not already done
      if (!_pusherService.isInitialized && response.pusherConfig.isValid) {
        await _pusherService.initialize(response.pusherConfig);
      }

      emit(
        ChatListLoaded(
          chats: response.chats,
          pusherConfig: response.pusherConfig,
        ),
      );

      // Subscribe to each chat's private channel to receive real-time messages
      try {
        // If API didn't provide a valid pusher config, try hardcoded fallback (for local testing)
        if (!_pusherService.isInitialized && !response.pusherConfig.isValid) {
          final fallback = getHardcodedPusherConfig();
          if (fallback != null && fallback.isValid) {
            await _pusherService.initialize(fallback);
          }
        }

        // Get current user ID for properly determining message ownership
        final currentUserId = await _chatService.getCurrentUserId();

        for (final chat in response.chats) {
          final channelName = 'private-chat.${chat.id}';
          if (_subscribedChannels.contains(channelName)) continue;
          await _pusherService.subscribeToChannel(channelName);
          _pusherService.bindToEvent(
            channelName: channelName,
            eventName: 'message.sent',
            callback: (event) {
              try {
                final message = event.toChatMessage(
                  currentUserId: currentUserId,
                );
                if (message != null) {
                  add(
                    ChatMessageReceived(
                      chatId: chat.id,
                      lastMessage: message.message,
                      timestamp: message.createdAt,
                    ),
                  );
                }
              } catch (e) {
                // ignore parse errors
              }
            },
          );
          _subscribedChannels.add(channelName);
        }
      } catch (e) {
        // Log but don't fail load
        // ignore: avoid_print
        print('Error subscribing to chat channels: $e');
      }
    } catch (e) {
      emit(ChatListError(e.toString()));
    }
  }

  Future<void> _onRefreshChats(
    RefreshChats event,
    Emitter<ChatListState> emit,
  ) async {
    add(LoadChats());
  }

  void _onChatUpdated(ChatUpdated event, Emitter<ChatListState> emit) {
    if (state is ChatListLoaded) {
      final currentState = state as ChatListLoaded;
      final updatedChats = currentState.chats.map((chat) {
        return chat.id == event.chat.id ? event.chat : chat;
      }).toList();

      emit(
        ChatListLoaded(
          chats: updatedChats,
          pusherConfig: currentState.pusherConfig,
        ),
      );
    }
  }

  void _onChatMessageReceived(
    ChatMessageReceived event,
    Emitter<ChatListState> emit,
  ) {
    if (state is ChatListLoaded) {
      final currentState = state as ChatListLoaded;
      final updatedChats = currentState.chats.map((chat) {
        if (chat.id == event.chatId) {
          return chat.copyWith(
            lastMessage: event.lastMessage,
            lastMessageAt: event.timestamp,
            unreadCount: chat.unreadCount + 1,
            updatedAt: event.timestamp,
          );
        }
        return chat;
      }).toList();

      // Sort by most recent activity
      updatedChats.sort(
        (a, b) => (b.lastMessageAt ?? b.updatedAt).compareTo(
          a.lastMessageAt ?? a.updatedAt,
        ),
      );

      emit(
        ChatListLoaded(
          chats: updatedChats,
          pusherConfig: currentState.pusherConfig,
        ),
      );
    }
  }
}
