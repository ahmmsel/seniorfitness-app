import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/discover_coach.dart';
import 'package:app/data/models/coach_detail.dart';

class DiscoverService {
  DiscoverService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<DiscoverCoachesResponse> discoverCoaches({
    int page = 1,
    int perPage = 10,
    String? specialty,
    int? minExperience,
    int? maxExperience,
    double? minNutritionPrice,
    double? maxNutritionPrice,
    double? minWorkoutPrice,
    double? maxWorkoutPrice,
    double? minFullPackagePrice,
    double? maxFullPackagePrice,
  }) async {
    Map<String, dynamic> query = {'page': page, 'per_page': perPage};

    void addParam(String key, dynamic value) {
      if (value == null) return;
      query[key] = value;
    }

    addParam('specialty', specialty);
    addParam('min_experience', minExperience);
    addParam('max_experience', maxExperience);
    addParam('min_nutrition_price', minNutritionPrice);
    addParam('max_nutrition_price', maxNutritionPrice);
    addParam('min_workout_price', minWorkoutPrice);
    addParam('max_workout_price', maxWorkoutPrice);
    addParam('min_full_package_price', minFullPackagePrice);
    addParam('max_full_package_price', maxFullPackagePrice);

    final response = await _apiClient.get(
      Endpoint.discoverCoaches,
      queryParameters: query,
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return DiscoverCoachesResponse.fromJson(data);
    }
    throw Exception('Unexpected response shape for discover coaches');
  }

  Future<CoachDetail> fetchCoachDetail(int coachId) async {
    final response = await _apiClient.get(
      Endpoint.discoverCoachDetail(coachId),
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return CoachDetail.fromJson(data);
    }
    throw Exception('Unexpected response shape for coach detail');
  }
}
