import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:dio/dio.dart';

/// Service for coach-scoped exercise CRUD operations.
class CoachExerciseService {
  final ApiClient _apiClient;

  CoachExerciseService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  /// Fetch coach exercises. Returns list of raw maps; caller can map to models.
  Future<List<Map<String, dynamic>>> fetchExercises({
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _apiClient.get(
        Endpoint.coachExercises,
        queryParameters: queryParameters,
      );
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when fetching coach exercises. Response: ${response.data}',
        );
      }
      final data = response.data;
      if (data is Map<String, dynamic>) {
        // some endpoints return {"data": [...]}
        final list = data['data'] ?? data['exercises'] ?? [];
        if (list is List) return List<Map<String, dynamic>>.from(list);
      } else if (data is List) {
        return List<Map<String, dynamic>>.from(data);
      }
      return const [];
    } catch (e) {
      rethrow;
    }
  }

  /// Create an exercise. `payload` contains non-file fields. `imagePath` is optional file path to attach.
  Future<Map<String, dynamic>> createExercise(
    Map<String, dynamic> payload, {
    String? imagePath,
  }) async {
    try {
      dynamic body = payload;
      if (imagePath != null) {
        final form = FormData.fromMap({
          ...payload,
          'image': await MultipartFile.fromFile(
            imagePath,
            filename: imagePath.split('/').last,
          ),
        });
        body = form;
      }

      final response = await _apiClient.post(
        Endpoint.coachExercises,
        data: body,
      );
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when creating exercise. Response: ${response.data}',
        );
      }

      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      return {'message': 'created', 'exercise': data};
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateExercise(
    String id,
    Map<String, dynamic> payload, {
    String? imagePath,
  }) async {
    try {
      dynamic body = payload;
      if (imagePath != null) {
        final form = FormData.fromMap({
          ...payload,
          'image': await MultipartFile.fromFile(
            imagePath,
            filename: imagePath.split('/').last,
          ),
        });
        body = form;
      }
      final endpoint = '${Endpoint.coachExercises}/$id';
      final response = await _apiClient.put(endpoint, data: body);
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when updating exercise. Response: ${response.data}',
        );
      }
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> deleteExercise(String id) async {
    try {
      final endpoint = '${Endpoint.coachExercises}/$id';
      final response = await _apiClient.delete(endpoint);
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when deleting exercise. Response: ${response.data}',
        );
      }
      return status >= 200 && status < 300;
    } catch (e) {
      rethrow;
    }
  }
}
