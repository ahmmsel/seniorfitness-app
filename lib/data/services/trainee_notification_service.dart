import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/trainee_notification.dart';

class TraineeNotificationService {
  TraineeNotificationService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<TraineeNotificationsResponse> fetchNotifications() async {
    final response = await _apiClient.get(Endpoint.traineeNotifications);
    final data = response.data;

    if (data is Map<String, dynamic>) {
      return TraineeNotificationsResponse.fromJson(data);
    }

    if (data is List) {
      return TraineeNotificationsResponse.fromJson({
        'count': data.length,
        'notifications': data,
      });
    }

    return const TraineeNotificationsResponse(count: 0, notifications: []);
  }
}
