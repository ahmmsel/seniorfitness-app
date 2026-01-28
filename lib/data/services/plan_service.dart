import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/coach_plan.dart';

class PlanService {
  PlanService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<CoachPlan>> fetchPlans() async {
    final response = await _apiClient.get(Endpoint.plans);
    final responseData = response.data;
    final listPayload = _extractList(responseData, key: 'plans');
    return listPayload.map(CoachPlan.fromJson).toList(growable: false);
  }

  Future<CoachPlan> fetchPlan(String id) async {
    final response = await _apiClient.get(Endpoint.planById(id));
    final responseData = response.data;
    final mapPayload = _extractMap(responseData, key: 'plan');
    return CoachPlan.fromJson(mapPayload);
  }

  Future<CoachPlan> createPlan(CoachPlan plan) async {
    final payload = _planPayload(plan);
    _logPlanPayload('POST', Endpoint.plans, payload);
    final response = await _apiClient.post(Endpoint.plans, data: payload);
    return _parsePlan(response.data);
  }

  Future<CoachPlan> updatePlan(String id, CoachPlan plan) async {
    final payload = _planPayload(plan);
    _logPlanPayload('PUT', Endpoint.planById(id), payload);
    final response = await _apiClient.put(Endpoint.planById(id), data: payload);
    return _parsePlan(response.data);
  }

  List<Map<String, dynamic>> _extractList(dynamic data, {String? key}) {
    final resolved = key != null && data is Map<String, dynamic>
        ? data[key]
        : data;
    if (resolved is List) {
      return resolved.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    if (resolved is Map<String, dynamic> && resolved['data'] is List) {
      return (resolved['data'] as List)
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    }
    return const [];
  }

  Map<String, dynamic> _extractMap(dynamic data, {String? key}) {
    final resolved = key != null && data is Map<String, dynamic>
        ? data[key]
        : data;
    if (resolved is Map<String, dynamic>) {
      return resolved;
    }
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(data['data'] as Map);
    }
    return const {};
  }

  CoachPlan _parsePlan(dynamic responseData) {
    final mapPayload = _extractMap(responseData, key: 'plan');
    return CoachPlan.fromJson(mapPayload);
  }

  Map<String, dynamic> _planPayload(CoachPlan plan) {
    final payload = <String, dynamic>{
      'trainee_plan_id': plan.traineePlanId,
      'type': plan.type,
      'title': plan.title,
      'description': plan.description,
      'workout_ids': plan.workoutIds,
      'meal_ids': plan.mealIds,
    };

    payload.removeWhere((_, value) {
      if (value == null) return true;
      if (value is String && value.trim().isEmpty) return true;
      return false;
    });
    return payload;
  }

  void _logPlanPayload(
    String method,
    String endpoint,
    Map<String, dynamic> payload,
  ) {
    assert(() {
      // ignore: avoid_print
      print('PlanService -> $method $endpoint payload: $payload');
      return true;
    }());
  }
}
