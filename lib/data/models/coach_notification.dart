import 'package:flutter/foundation.dart';

@immutable
class CoachNotificationItem {
  const CoachNotificationItem({
    required this.id,
    required this.type,
    this.title,
    this.message,
    required this.data,
    this.readAt,
    required this.createdAt,
    this.timeAgo,
  });

  final String id;
  final String type;
  final String? title;
  final String? message;
  final Map<String, dynamic> data;
  final String? readAt;
  final String createdAt;
  final String? timeAgo;

  factory CoachNotificationItem.fromJson(Map<String, dynamic> json) {
    return CoachNotificationItem(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      title: json['title']?.toString(),
      message: json['message']?.toString(),
      data: (json['data'] is Map)
          ? Map<String, dynamic>.from(json['data'])
          : {},
      readAt: json['read_at']?.toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      timeAgo: json['time_ago']?.toString(),
    );
  }
}

@immutable
class CoachNotificationsResponse {
  const CoachNotificationsResponse({
    required this.count,
    required this.notifications,
  });

  final int count;
  final List<CoachNotificationItem> notifications;

  factory CoachNotificationsResponse.fromJson(Map<String, dynamic> json) {
    final rawList =
        json['notifications'] as List? ?? json['data'] as List? ?? [];
    final list = rawList
        .whereType<Map<String, dynamic>>()
        .map((item) => CoachNotificationItem.fromJson(item))
        .toList(growable: false);

    final cnt = json['count'] is int
        ? json['count'] as int
        : (json['count'] == null
              ? list.length
              : int.tryParse(json['count'].toString()) ?? list.length);

    return CoachNotificationsResponse(count: cnt, notifications: list);
  }
}
