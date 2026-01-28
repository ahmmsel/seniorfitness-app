import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/coach_notification.dart';

class CoachNotificationService {
  CoachNotificationService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Fetch unread coach notifications (server currently returns unread only).
  Future<CoachNotificationsResponse> fetchNotifications() async {
    final response = await _apiClient.get(Endpoint.coachNotifications);
    final data = response.data;

    if (data is Map<String, dynamic>) {
      return CoachNotificationsResponse.fromJson(data);
    }

    // Fallback: construct from list response
    if (data is List) {
      return CoachNotificationsResponse.fromJson({
        'count': data.length,
        'notifications': data,
      });
    }

    return const CoachNotificationsResponse(count: 0, notifications: []);
  }

  /// Attempts to mark a notification as read. The controller currently
  /// may not provide such endpoint; this will try `coach/notifications/{id}/read`.
  Future<void> markNotificationRead(String id) async {
    try {
      await _apiClient.post('coach/notifications/$id/read');
    } catch (err) {
      rethrow;
    }
  }
}
