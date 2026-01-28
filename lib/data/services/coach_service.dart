import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:dio/dio.dart';
import 'package:app/data/models/coach_profile_summary.dart';
import 'package:app/data/models/coach_analytics.dart';

class CoachService {
  final ApiClient apiClient = ApiClient();

  Future<void> createCoachProfile(
    Map<String, dynamic> data, {
    String? profileImagePath,
  }) async {
    try {
      if (profileImagePath != null && profileImagePath.isNotEmpty) {
        final formData = FormData.fromMap({
          ...data,
          'profile_image': await MultipartFile.fromFile(profileImagePath),
        });
        await apiClient.post(
          Endpoint.coachProfile,
          data: formData,
          options: Options(contentType: 'multipart/form-data'),
        );
      } else {
        await apiClient.post(Endpoint.coachProfile, data: data);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<CoachProfileSummary> fetchCoachProfileSummary() async {
    try {
      final response = await apiClient.get(Endpoint.coachProfile);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return CoachProfileSummary.fromJson(data);
      }
      return CoachProfileSummary.empty();
    } catch (e) {
      rethrow;
    }
  }

  Future<CoachAnalytics> fetchCoachAnalytics() async {
    try {
      final response = await apiClient.get(Endpoint.coachAnalytics);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final payload = data['data'];
        if (payload is Map<String, dynamic>) {
          return CoachAnalytics.fromJson(payload);
        }
        // Some environments return the analytics payload at the root level
        return CoachAnalytics.fromJson(data);
      }
      return CoachAnalytics.empty();
    } catch (e) {
      rethrow;
    }
  }
}
