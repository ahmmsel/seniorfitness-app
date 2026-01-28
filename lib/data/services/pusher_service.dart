import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoint.dart';
import '../models/pusher_config.dart';
import '../models/chat_message.dart';

class PusherService {
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  PusherChannelsFlutter? _pusher;
  bool _isInitialized = false;

  // Event callbacks
  final Map<String, List<Function(PusherEvent)>> _eventCallbacks = {};
  final Map<String, List<Function(String)>> _connectionCallbacks = {};

  /// Initialize Pusher with configuration
  Future<void> initialize(PusherConfig config) async {
    try {
      if (_isInitialized) {
        await disconnect();
      }

      _pusher = PusherChannelsFlutter.getInstance();

      await _pusher!.init(
        apiKey: config.appKey,
        cluster: config.cluster,
        onConnectionStateChange: _onConnectionStateChanged,
        onError: _onError,
        onSubscriptionSucceeded: _onSubscriptionSucceeded,
        onEvent: _onEvent,
        onSubscriptionError: _onSubscriptionError,
        onDecryptionFailure: _onDecryptionFailure,
        onMemberAdded: _onMemberAdded,
        onMemberRemoved: _onMemberRemoved,
        onAuthorizer: (channelName, socketId, options) async {
          return await _onAuthorizer(
            channelName,
            socketId,
            config.authEndpoint,
          );
        },
      );

      await _pusher!.connect();
      _isInitialized = true;
      debugPrint('PusherService initialized successfully');
    } catch (e) {
      debugPrint('PusherService initialization error: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  /// Authorize private channels with Laravel backend
  Future<dynamic> _onAuthorizer(
    String channelName,
    String socketId,
    String authEndpoint,
  ) async {
    try {
      final apiClient = ApiClient();

      // Normalize auth endpoint to a relative path so ApiClient (which has
      // Endpoint.baseUrl) composes the final URL as
      // `${Endpoint.baseUrl}broadcasting/auth`.
      String path = authEndpoint;

      // If the authEndpoint is an absolute URL that starts with baseUrl,
      // strip the baseUrl to get the relative path.
      if (path.startsWith(Endpoint.baseUrl)) {
        path = path.replaceFirst(Endpoint.baseUrl, '');
      }

      // Remove any leading slash so Dio combines baseUrl + path correctly
      if (path.startsWith('/')) {
        path = path.substring(1);
      }

      final response = await apiClient.post(
        path,
        data: {'socket_id': socketId, 'channel_name': channelName},
      );

      debugPrint('Pusher auth successful for $channelName');
      return response.data;
    } catch (e) {
      debugPrint('Pusher auth error for $channelName: $e');
      rethrow;
    }
  }

  /// Subscribe to a channel
  Future<void> subscribeToChannel(String channelName) async {
    if (!_isInitialized || _pusher == null) {
      debugPrint('PusherService not initialized');
      return;
    }

    try {
      debugPrint('Pusher subscribe requested for: $channelName');
      await _pusher!.subscribe(channelName: channelName);
      debugPrint('Subscribed to channel: $channelName');
    } catch (e) {
      debugPrint('Error subscribing to channel $channelName: $e');
      rethrow;
    }
  }

  /// Unsubscribe from a channel
  Future<void> unsubscribeFromChannel(String channelName) async {
    if (!_isInitialized || _pusher == null) {
      return;
    }

    try {
      await _pusher!.unsubscribe(channelName: channelName);
      debugPrint('Unsubscribed from channel: $channelName');
    } catch (e) {
      debugPrint('Error unsubscribing from channel $channelName: $e');
    }
  }

  /// Bind to an event on a channel
  void bindToEvent({
    required String channelName,
    required String eventName,
    required Function(PusherEvent) callback,
  }) {
    final key = '$channelName:$eventName';
    _eventCallbacks[key] ??= [];
    _eventCallbacks[key]!.add(callback);
    debugPrint(
      'Bound to event $eventName on channel $channelName (callbacks: ${_eventCallbacks[key]!.length})',
    );
  }

  /// Unbind from an event
  void unbindFromEvent({
    required String channelName,
    required String eventName,
    Function(PusherEvent)? callback,
  }) {
    final key = '$channelName:$eventName';
    if (callback != null) {
      _eventCallbacks[key]?.remove(callback);
    } else {
      _eventCallbacks.remove(key);
    }
    debugPrint('Unbound from event $eventName on channel $channelName');
  }

  /// Listen for connection state changes
  void onConnectionStateChange(Function(String) callback) {
    _connectionCallbacks['connection'] ??= [];
    _connectionCallbacks['connection']!.add(callback);
  }

  /// Disconnect from Pusher
  Future<void> disconnect() async {
    if (_pusher != null) {
      try {
        await _pusher!.disconnect();
        debugPrint('PusherService disconnected');
      } catch (e) {
        debugPrint('Error disconnecting PusherService: $e');
      }
    }
    _isInitialized = false;
    _eventCallbacks.clear();
    _connectionCallbacks.clear();
  }

  /// Get connection state
  String get connectionState => _pusher != null ? 'CONNECTED' : 'DISCONNECTED';

  /// Check if initialized
  bool get isInitialized => _isInitialized;

  /// Event handlers
  void _onConnectionStateChanged(String currentState, String previousState) {
    debugPrint(
      'Pusher connection state changed: $previousState -> $currentState',
    );

    for (final callback in _connectionCallbacks['connection'] ?? []) {
      try {
        callback(currentState);
      } catch (e) {
        debugPrint('Error in connection state callback: $e');
      }
    }
  }

  void _onError(String message, int? code, dynamic e) {
    debugPrint('Pusher error: $message (code: $code)');
  }

  void _onSubscriptionSucceeded(String channelName, dynamic data) {
    debugPrint('Successfully subscribed to: $channelName');
  }

  void _onEvent(PusherEvent event) {
    // Verbose raw event logging for debugging
    try {
      debugPrint(
        'Pusher event received -> channel: ${event.channelName}, event: ${event.eventName}',
      );
      debugPrint('Pusher event raw data: ${event.data}');
      final parsed = event.parsedData;
      if (parsed != null) debugPrint('Pusher event parsed JSON: $parsed');
    } catch (e) {
      debugPrint('Error printing raw event: $e');
    }

    final key = '${event.channelName}:${event.eventName}';
    final callbacks = _eventCallbacks[key];

    if (callbacks != null) {
      for (final callback in callbacks) {
        try {
          callback(event);
        } catch (e) {
          debugPrint('Error in event callback: $e');
        }
      }
    }
  }

  void _onSubscriptionError(String message, dynamic e) {
    debugPrint('Pusher subscription error: $message');
  }

  void _onDecryptionFailure(String event, String reason) {
    debugPrint('Pusher decryption failure: $event - $reason');
  }

  void _onMemberAdded(String channelName, PusherMember member) {
    debugPrint('Member added to $channelName: ${member.userId}');
  }

  void _onMemberRemoved(String channelName, PusherMember member) {
    debugPrint('Member removed from $channelName: ${member.userId}');
  }
}

/// Extension to easily parse chat messages from Pusher events
extension PusherEventExtensions on PusherEvent {
  /// Parse ChatMessage from Pusher event with current user ID for `isMine` property
  /// If [currentUserId] is null, defaults to false (message from others)
  ChatMessage? toChatMessage({int? currentUserId}) {
    try {
      // Parse the event data from message.sent event.
      // `event.data` can be either a JSON string or already a Map depending on
      // platform/SDK behavior, so handle both cases.
      final raw = data;
      late final Map<String, dynamic> eventData;
      if (raw is String) {
        eventData = jsonDecode(raw) as Map<String, dynamic>;
      } else if (raw is Map) {
        // Ensure the map has String keys
        eventData = Map<String, dynamic>.from(raw.cast<String, dynamic>());
      } else {
        debugPrint('Unsupported Pusher event data type: ${raw.runtimeType}');
        return null;
      }

      // Laravel broadcasts message.sent with this structure:
      // { message_id, chat_id, message, sender_id, sender_type, sender: {}, read_at, created_at }

      // Use ChatMessage.fromRealtimeEvent if we have currentUserId to properly set isMine
      if (currentUserId != null) {
        return ChatMessage.fromRealtimeEvent({
          'id': eventData['message_id'],
          'chat_id': eventData['chat_id'],
          'body': eventData['message'] ?? eventData['body'],
          'data': eventData['data'],
          'sender': eventData['sender'],
          'sender_id': eventData['sender_id'],
          'sender_type': eventData['sender_type'],
          'read_at': eventData['read_at'],
          'created_at': eventData['created_at'],
        }, currentUserId);
      }

      // Fallback to fromJson with is_mine = false (for backward compatibility)
      final fullMessageData = {
        'id': eventData['message_id'],
        'chat_id': eventData['chat_id'],
        'message': eventData['message'] ?? eventData['body'],
        'body': eventData['message'] ?? eventData['body'],
        'data': eventData['data'],
        'sender': eventData['sender'],
        'sender_id': eventData['sender_id'],
        'sender_type': eventData['sender_type'],
        'is_mine': false, // Real-time messages are from others
        'read_at': eventData['read_at'],
        'created_at': eventData['created_at'],
      };

      // Print parsed message to terminal for debugging
      try {
        debugPrint('Pusher -> Parsed ChatMessage data: $fullMessageData');
      } catch (_) {}

      return ChatMessage.fromJson(fullMessageData);
    } catch (e) {
      debugPrint('Error parsing chat message from Pusher event: $e');
      return null;
    }
  }

  Map<String, dynamic>? get parsedData {
    try {
      final raw = data;
      if (raw is String) {
        return jsonDecode(raw) as Map<String, dynamic>;
      } else if (raw is Map) {
        return Map<String, dynamic>.from(raw.cast<String, dynamic>());
      } else {
        debugPrint('Unsupported Pusher event data type: ${raw.runtimeType}');
        return null;
      }
    } catch (e) {
      debugPrint('Error parsing Pusher event data: $e');
      return null;
    }
  }
}
