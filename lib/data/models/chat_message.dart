import 'chat_participant.dart';

class ChatMessage {
  final int id;
  final String body;
  final Map<String, dynamic>? data;
  final ChatParticipant sender;
  final bool isMine;
  final DateTime? readAt;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.body,
    this.data,
    required this.sender,
    required this.isMine,
    this.readAt,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    // Handle both 'message' and 'body' fields from different API responses
    final messageText =
        (json['message'] as String?) ?? (json['body'] as String?) ?? '';

    return ChatMessage(
      id: json['id'] as int,
      body: messageText,
      data: json['data'] as Map<String, dynamic>?,
      sender: ChatParticipant.fromJson(json['sender'] as Map<String, dynamic>),
      isMine: (json['is_mine'] as bool?) ?? false,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Parse Pusher realtime broadcast event
  /// Handles Laravel broadcast payload from MessageSent event
  /// Expected payload: {id, chat_id, body, sender_id, sender, created_at}
  factory ChatMessage.fromRealtimeEvent(
    Map<String, dynamic> json,
    int currentUserId,
  ) {
    final senderId = json['sender_id'] as int;

    return ChatMessage(
      id: json['id'] as int,
      body: json['body'] as String,
      data: json['data'] as Map<String, dynamic>?,
      sender: json['sender'] != null
          ? ChatParticipant.fromJson(json['sender'] as Map<String, dynamic>)
          : ChatParticipant(
              id: senderId,
              name: 'User',
              type: 'unknown',
              profileImageUrl: null,
            ),
      isMine: senderId == currentUserId,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'body': body,
      'data': data,
      'sender': sender.toJson(),
      'is_mine': isMine,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isRead => readAt != null;

  /// Convenience getters for UI compatibility
  bool get isFromCurrentUser => isMine;
  String get message => body;
  String get senderName => sender.name;
  String get senderType => sender.type;

  ChatMessage copyWith({
    int? id,
    String? body,
    Map<String, dynamic>? data,
    ChatParticipant? sender,
    bool? isMine,
    DateTime? readAt,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      body: body ?? this.body,
      data: data ?? this.data,
      sender: sender ?? this.sender,
      isMine: isMine ?? this.isMine,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessage &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
