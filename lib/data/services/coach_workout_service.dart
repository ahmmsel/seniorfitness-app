import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:dio/dio.dart';

/// Service for coach-scoped workout CRUD operations.
class CoachWorkoutService {
  final ApiClient _apiClient;

  CoachWorkoutService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<Map<String, dynamic>>> fetchWorkouts({
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _apiClient.get(
        Endpoint.coachWorkouts,
        queryParameters: queryParameters,
      );
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when fetching coach workouts. Response: ${response.data}',
        );
      }
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final list = data['data'] ?? data['workouts'] ?? [];
        if (list is List) return List<Map<String, dynamic>>.from(list);
      } else if (data is List) {
        return List<Map<String, dynamic>>.from(data);
      }
      return const [];
    } catch (e) {
      rethrow;
    }
  }

  /// Create workout. `exerciseIds` will be sent as `exercise_ids[]` in the form data.
  Future<Map<String, dynamic>> createWorkout(
    Map<String, dynamic> payload, {
    List<int>? exerciseIds,
    String? imagePath,
  }) async {
    try {
      final map = Map<String, dynamic>.from(payload);
      if (exerciseIds != null) {
        for (var id in exerciseIds) {
          map.putIfAbsent('exercise_ids[]', () => <int>[]);
          (map['exercise_ids[]'] as List).add(id);
        }
      }

      dynamic body = map;
      if (imagePath != null) {
        final form = FormData.fromMap({
          ...map,
          'image': await MultipartFile.fromFile(
            imagePath,
            filename: imagePath.split('/').last,
          ),
        });
        body = form;
      }

      final response = await _apiClient.post(
        Endpoint.coachWorkouts,
        data: body,
      );
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when creating coach workout. Response: ${response.data}',
        );
      }

      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateWorkout(
    String id,
    Map<String, dynamic> payload, {
    List<int>? exerciseIds,
    String? imagePath,
  }) async {
    try {
      final map = Map<String, dynamic>.from(payload);
      if (exerciseIds != null) {
        for (var ex in exerciseIds) {
          map.putIfAbsent('exercise_ids[]', () => <int>[]);
          (map['exercise_ids[]'] as List).add(ex);
        }
      }

      dynamic body = map;
      if (imagePath != null) {
        final form = FormData.fromMap({
          ...map,
          'image': await MultipartFile.fromFile(
            imagePath,
            filename: imagePath.split('/').last,
          ),
        });
        body = form;
      }

      final endpoint = '${Endpoint.coachWorkouts}/$id';
      final response = await _apiClient.put(endpoint, data: body);
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when updating coach workout. Response: ${response.data}',
        );
      }
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> deleteWorkout(String id) async {
    try {
      final endpoint = '${Endpoint.coachWorkouts}/$id';
      final response = await _apiClient.delete(endpoint);
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when deleting coach workout. Response: ${response.data}',
        );
      }
      return status >= 200 && status < 300;
    } catch (e) {
      rethrow;
    }
  }
}
