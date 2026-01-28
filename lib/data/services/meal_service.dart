import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/meal.dart';

class MealService {
  final ApiClient apiClient = ApiClient();

  Future<List<Meal>> fetchMeals({Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await apiClient.get(
        Endpoint.meals,
        queryParameters: queryParameters,
      );

      // Some backends may return an error payload or status code (e.g. 403).
      final status = response.statusCode ?? 0;
      if (status == 403) {
        // include response body in error for debugging
        final body = response.data;
        throw Exception('Forbidden (403) when fetching meals. Response: $body');
      }

      final responseData = response.data;

      if (responseData is Map<String, dynamic> &&
          responseData['data'] is List) {
        return Meal.fromJsonList(responseData['data'] as List);
      }

      if (responseData is List) {
        return Meal.fromJsonList(responseData);
      }

      // Unexpected shape — return empty list rather than crashing.
      return const [];
    } on Exception {
      rethrow;
    }
  }

  Future<Meal> fetchMeal(String mealId) async {
    try {
      final response = await apiClient.get('${Endpoint.meals}/$mealId');

      final responseData = response.data;
      final meal = Meal.fromJson(responseData);

      return meal;
    } catch (e) {
      rethrow;
    }
  }
}
