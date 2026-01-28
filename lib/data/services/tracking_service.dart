import 'package:app/core/api/api_client.dart';
import 'package:app/data/models/tracking_session.dart';
import 'package:app/data/models/route_model.dart';

export 'package:app/data/models/tracking_session.dart' show SessionType;

class TrackingService {
  final ApiClient _apiClient = ApiClient();

  /// Start a new tracking session
  /// [type] can be 'walking' or 'running'
  Future<TrackingSession> startSession({
    SessionType type = SessionType.walking,
  }) async {
    final endpoint = '/tracking/${type.apiValue}/start';
    final response = await _apiClient.post(endpoint);
    return TrackingSession.fromJson(
      response.data['session'] as Map<String, dynamic>,
    );
  }

  /// Finish tracking session
  Future<TrackingSession> finishSession({
    required int sessionId,
    required double distance,
    required int timeSeconds,
    required int steps,
    int? bpm,
    required double pace,
    required int calories,
    RouteModel? route, // Optional route data
  }) async {
    final data = <String, dynamic>{
      'session_id': sessionId,
      'distance': distance,
      'time_seconds': timeSeconds,
      'steps': steps,
      if (bpm != null) 'bpm': bpm,
      'pace': pace,
      'calories': calories,
    };

    // Add route if available and valid
    if (route != null && route.isValid) {
      data['route'] = route.toJson();
    }

    final response = await _apiClient.post('/tracking/finish', data: data);
    return TrackingSession.fromJson(
      response.data['session'] as Map<String, dynamic>,
    );
  }

  /// Get tracking history with pagination
  Future<Map<String, dynamic>> getHistory({
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await _apiClient.get(
      '/tracking/history',
      queryParameters: {'page': page, 'per_page': perPage},
    );

    final sessions = (response.data['sessions'] as List)
        .map((json) => TrackingSession.fromJson(json as Map<String, dynamic>))
        .toList();

    return {'sessions': sessions, 'pagination': response.data['pagination']};
  }

  /// Share session to community
  Future<void> shareToCommunity(int sessionId, {String? description}) async {
    await _apiClient.post(
      '/progress/share/$sessionId',
      data: {'description': description ?? ''},
    );
  }

  /// Push live progress so the backend (and other clients) can follow in real-time.
  Future<void> syncProgress({
    required int sessionId,
    required double distance,
    required int steps,
    required int elapsedSeconds,
    required double pace,
    required int calories,
    double? latitude,
    double? longitude,
  }) async {
    await _apiClient.post(
      '/tracking/progress',
      data: {
        'session_id': sessionId,
        'distance': distance,
        'steps': steps,
        'time_seconds': elapsedSeconds,
        'pace': pace,
        'calories': calories,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
  }

  /// Fetch a specific session (useful when resuming tracking after app restart).
  Future<TrackingSession> fetchSession(int sessionId) async {
    final response = await _apiClient.get('/tracking/session/$sessionId');
    return TrackingSession.fromJson(
      response.data['session'] as Map<String, dynamic>,
    );
  }

  /// Fetch route data for a specific session
  Future<RouteModel?> fetchSessionRoute(int sessionId) async {
    try {
      final response = await _apiClient.get(
        '/tracking/session/$sessionId/route',
      );
      if (response.data['route'] != null) {
        return RouteModel.fromJson(
          response.data['route'] as Map<String, dynamic>,
        );
      }
      return null;
    } catch (e) {
      // Route not available or endpoint not implemented yet
      return null;
    }
  }
}
