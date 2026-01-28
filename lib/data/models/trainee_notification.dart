import 'package:flutter/foundation.dart';

@immutable
class TraineeNotificationItem {
  const TraineeNotificationItem({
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

  factory TraineeNotificationItem.fromJson(Map<String, dynamic> json) {
    return TraineeNotificationItem(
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
class TraineeNotificationsResponse {
  const TraineeNotificationsResponse({
    required this.count,
    required this.notifications,
  });

  final int count;
  final List<TraineeNotificationItem> notifications;

  factory TraineeNotificationsResponse.fromJson(Map<String, dynamic> json) {
    final dataWrapper = json['data'];
    final rawList =
        (dataWrapper is Map<String, dynamic>
                ? dataWrapper['notifications']
                : json['notifications'])
            as List? ??
        [];
    final list = rawList
        .whereType<Map<String, dynamic>>()
        .map(TraineeNotificationItem.fromJson)
        .toList(growable: false);

    final rawCount = dataWrapper is Map<String, dynamic>
        ? dataWrapper['count'] ?? list.length
        : json['count'] ?? list.length;
    final count = rawCount is int
        ? rawCount
        : int.tryParse(rawCount.toString()) ?? list.length;

    return TraineeNotificationsResponse(count: count, notifications: list);
  }
}
