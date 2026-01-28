import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/storage/secure_storage.dart';
import '../models/chat.dart';
import '../models/chat_message.dart';
import '../models/chat_pagination.dart';
import '../models/pusher_config.dart';

class ChatService {
  final ApiClient _apiClient = ApiClient();
  final SecureStorage _secureStorage = SecureStorage();

  /// Get all chats for the authenticated user
  Future<ChatListResponse> getChats() async {
    try {
      final response = await _apiClient.get('chats');

      if (response.data['status'] == 'success') {
        final data = response.data['data'];
        final chatsJson = data['chats'] as List;

        // Handle optional pusher_config - create default if missing
        final pusherConfigJson = data['pusher_config'] as Map<String, dynamic>?;
        final pusherConfig = pusherConfigJson != null
            ? PusherConfig.fromJson(pusherConfigJson)
            : PusherConfig(appKey: '', cluster: '', authEndpoint: '');

        return ChatListResponse(
          chats: chatsJson.map((json) => Chat.fromJson(json)).toList(),
          pusherConfig: pusherConfig,
        );
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get chats');
      }
    } catch (e) {
      debugPrint('ChatService.getChats error: $e');
      rethrow;
    }
  }

  /// Start a new chat or get existing one
  Future<StartChatResponse> startChat({
    required int participantId,
    required String participantType,
  }) async {
    try {
      final response = await _apiClient.post(
        'chats/start',
        data: {
          'participant_id': participantId,
          'participant_type': participantType,
        },
      );

      if (response.data['status'] == 'success') {
        final data = response.data['data'];
        return StartChatResponse(
          chat: Chat.fromJson(data['chat']),
          pusherChannel: (data['pusher_channel'] as String?) ?? '',
          pusherEvents: data['pusher_events'] != null
              ? Map<String, String>.from(data['pusher_events'])
              : <String, String>{},
        );
      } else {
        throw Exception(response.data['message'] ?? 'Failed to start chat');
      }
    } on DioException catch (e) {
      final errorMessage = _extractChatErrorMessage(e);
      throw ChatServiceException(errorMessage, e);
    } catch (e) {
      debugPrint('ChatService.startChat error: $e');
      rethrow;
    }
  }

  /// Get chat with messages
  Future<ChatDetailResponse> getChatWithMessages({
    required int chatId,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final response = await _apiClient.get(
        'chats/$chatId',
        queryParameters: {'page': page, 'per_page': perPage},
      );

      if (response.data['status'] == 'success') {
        final data = response.data['data'];
        final messagesJson = data['messages'] as List;

        return ChatDetailResponse(
          chat: Chat.fromJson(data['chat']),
          messages: messagesJson
              .map((json) => ChatMessage.fromJson(json))
              .toList(),
          pagination: ChatPagination.fromJson(data['pagination']),
          pusherChannel: data['real_time']?['pusher_channel'] as String? ?? '',
          pusherEvents: data['real_time']?['events'] != null
              ? Map<String, String>.from(data['real_time']['events'])
              : <String, String>{},
        );
      } else {
        throw Exception(response.data['message'] ?? 'Failed to get chat');
      }
    } catch (e) {
      debugPrint('ChatService.getChatWithMessages error: $e');
      rethrow;
    }
  }

  /// Send a message
  Future<SendMessageResponse> sendMessage({
    required int chatId,
    required String message,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _apiClient.post(
        'chats/$chatId/message',
        data: {'message': message, if (data != null) 'data': data},
      );

      if (response.data['status'] == 'success') {
        final responseData = response.data['data'];
        final broadcastInfoJson =
            responseData['broadcast_info'] as Map<String, dynamic>?;
        return SendMessageResponse(
          message: ChatMessage.fromJson(responseData['message']),
          broadcastInfo: broadcastInfoJson != null
              ? BroadcastInfo.fromJson(broadcastInfoJson)
              : null,
        );
      } else {
        throw Exception(response.data['message'] ?? 'Failed to send message');
      }
    } on DioException catch (e) {
      final errorMessage = _extractChatErrorMessage(e);
      throw ChatServiceException(errorMessage, e);
    } catch (e) {
      debugPrint('ChatService.sendMessage error: $e');
      rethrow;
    }
  }

  /// Mark messages as read
  Future<ReadResponse> markAsRead(int chatId) async {
    try {
      final response = await _apiClient.post('chats/$chatId/read');

      if (response.data is Map && response.data['status'] == 'success') {
        final responseData = response.data as Map<String, dynamic>;

        // 'data' may be a Map, a List, or an int depending on backend implementation.
        final rawData = responseData['data'];

        int markedCount = 0;
        DateTime lastReadAt = DateTime.now();

        if (rawData is Map<String, dynamic>) {
          final mc =
              rawData['marked_count'] ??
              rawData['count'] ??
              responseData['marked_count'];
          final lra = rawData['last_read_at'] ?? responseData['last_read_at'];
          markedCount = mc is int
              ? mc
              : int.tryParse(mc?.toString() ?? '') ?? 0;
          if (lra != null) {
            try {
              lastReadAt = DateTime.parse(lra as String);
            } catch (_) {
              lastReadAt = DateTime.now();
            }
          }
        } else if (rawData is List) {
          // If backend returns a list of message IDs
          markedCount = rawData.length;
          final lra = responseData['last_read_at'];
          if (lra != null) {
            try {
              lastReadAt = DateTime.parse(lra as String);
            } catch (_) {
              lastReadAt = DateTime.now();
            }
          }
        } else if (rawData is int) {
          markedCount = rawData;
          final lra = responseData['last_read_at'];
          if (lra != null) {
            try {
              lastReadAt = DateTime.parse(lra as String);
            } catch (_) {
              lastReadAt = DateTime.now();
            }
          }
        } else {
          // Fallback parse
          markedCount = int.tryParse(rawData?.toString() ?? '') ?? 0;
          final lra = responseData['last_read_at'];
          if (lra != null) {
            try {
              lastReadAt = DateTime.parse(lra as String);
            } catch (_) {
              lastReadAt = DateTime.now();
            }
          }
        }

        return ReadResponse(markedCount: markedCount, lastReadAt: lastReadAt);
      }

      throw Exception(response.data?['message'] ?? 'Failed to mark as read');
    } catch (e) {
      debugPrint('ChatService.markAsRead error: $e');
      rethrow;
    }
  }

  /// Get broadcasting information
  Future<BroadcastInfo> getBroadcastInfo() async {
    try {
      final response = await _apiClient.get('broadcast/info');

      if (response.data['status'] == 'success') {
        return BroadcastInfo(
          channel: '',
          event: '',
          timestamp: DateTime.now(),
          broadcasted: true,
        );
      } else {
        throw Exception(
          response.data['message'] ?? 'Failed to get broadcast info',
        );
      }
    } catch (e) {
      debugPrint('ChatService.getBroadcastInfo error: $e');
      rethrow;
    }
  }

  /// Get current user ID from secure storage
  /// Returns null if user data is not available
  Future<int?> getCurrentUserId() async {
    return _secureStorage.getCurrentUserId();
  }
}

/// Response models
class ChatListResponse {
  final List<Chat> chats;
  final PusherConfig pusherConfig;

  ChatListResponse({required this.chats, required this.pusherConfig});
}

class StartChatResponse {
  final Chat chat;
  final String pusherChannel;
  final Map<String, String> pusherEvents;

  StartChatResponse({
    required this.chat,
    required this.pusherChannel,
    required this.pusherEvents,
  });
}

class ChatDetailResponse {
  final Chat chat;
  final List<ChatMessage> messages;
  final ChatPagination pagination;
  final String pusherChannel;
  final Map<String, String> pusherEvents;

  ChatDetailResponse({
    required this.chat,
    required this.messages,
    required this.pagination,
    required this.pusherChannel,
    required this.pusherEvents,
  });
}

class SendMessageResponse {
  final ChatMessage message;
  final BroadcastInfo? broadcastInfo;

  SendMessageResponse({required this.message, this.broadcastInfo});
}

class BroadcastInfo {
  final String channel;
  final String event;
  final DateTime timestamp;
  final bool broadcasted;

  BroadcastInfo({
    required this.channel,
    required this.event,
    required this.timestamp,
    required this.broadcasted,
  });

  factory BroadcastInfo.fromJson(Map<String, dynamic> json) {
    return BroadcastInfo(
      channel: json['channel'] as String,
      event: json['event'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      broadcasted: json['broadcasted'] as bool,
    );
  }
}

/// Thrown when [ChatService] encounters an error.
class ChatServiceException implements Exception {
  final String message;
  final Object? cause;

  ChatServiceException(this.message, [this.cause]);

  @override
  String toString() => message;
}

class ReadResponse {
  final int markedCount;
  final DateTime lastReadAt;

  ReadResponse({required this.markedCount, required this.lastReadAt});
}

/// Helper function to extract user-friendly Arabic error message from DioException
String _extractChatErrorMessage(DioException error) {
  final response = error.response;
  if (response == null) {
    return 'خطأ في الاتصال بالخادم';
  }

  final data = response.data;
  if (data is Map<String, dynamic>) {
    // Handle 422 ValidationException with errors object
    if (response.statusCode == 422) {
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        // Get first error message from errors object
        final firstKey = errors.keys.firstOrNull;
        if (firstKey != null) {
          final messages = errors[firstKey];
          if (messages is List && messages.isNotEmpty) {
            return messages[0].toString();
          }
        }
      }
    }

    // Handle 403 AuthorizationException or other errors with message
    final message = data['message'];
    if (message != null && message.toString().isNotEmpty) {
      return message.toString();
    }
  }

  // Fallback to generic error
  return 'حدث خطأ ما. الرجاء المحاولة مرة أخرى';
}
