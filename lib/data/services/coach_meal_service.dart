import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:dio/dio.dart';

/// Service for coach-scoped meal CRUD operations.
class CoachMealService {
  final ApiClient _apiClient;

  CoachMealService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  Future<List<Map<String, dynamic>>> fetchMeals({
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _apiClient.get(
        Endpoint.coachMeals,
        queryParameters: queryParameters,
      );
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when fetching coach meals. Response: ${response.data}',
        );
      }
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final list = data['data'] ?? data['meals'] ?? [];
        if (list is List) return List<Map<String, dynamic>>.from(list);
      } else if (data is List) {
        return List<Map<String, dynamic>>.from(data);
      }
      return const [];
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createMeal(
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

      final response = await _apiClient.post(Endpoint.coachMeals, data: body);
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when creating coach meal. Response: ${response.data}',
        );
      }
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateMeal(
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
      final endpoint = '${Endpoint.coachMeals}/$id';
      final response = await _apiClient.put(endpoint, data: body);
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when updating coach meal. Response: ${response.data}',
        );
      }
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> deleteMeal(String id) async {
    try {
      final endpoint = '${Endpoint.coachMeals}/$id';
      final response = await _apiClient.delete(endpoint);
      final status = response.statusCode ?? 0;
      if (status == 403) {
        throw Exception(
          'Forbidden (403) when deleting coach meal. Response: ${response.data}',
        );
      }
      return status >= 200 && status < 300;
    } catch (e) {
      rethrow;
    }
  }
}
