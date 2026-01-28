import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/trainee_plan_request.dart';
import 'package:dio/dio.dart';

class CoachPlanRequestService {
  CoachPlanRequestService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<TraineePlanRequestsBundle> fetchRequests() async {
    final responses = await Future.wait<Response<dynamic>>([
      _apiClient.get(Endpoint.coachTraineePlansPending),
      _apiClient.get(Endpoint.coachTraineePlansCompleted),
    ]);

    final pending = _parseList(responses[0].data, 'pending');
    final completed = _parseList(responses[1].data, 'completed');

    return TraineePlanRequestsBundle(pending: pending, completed: completed);
  }

  List<TraineePlanRequest> _parseList(dynamic payload, String key) {
    if (payload is Map<String, dynamic>) {
      final raw = payload[key];
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(
              (item) =>
                  TraineePlanRequest.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      }
    }
    if (payload is List) {
      return payload
          .whereType<Map<String, dynamic>>()
          .map(
            (item) =>
                TraineePlanRequest.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }
    return const [];
  }
}
