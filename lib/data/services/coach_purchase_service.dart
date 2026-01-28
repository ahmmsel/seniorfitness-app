import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/coach_plan.dart';
import 'package:app/data/models/coach_purchase.dart';
import 'package:dio/dio.dart';

class CoachPurchaseService {
  CoachPurchaseService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<CoachPurchase>> fetchPurchases({
    String status = 'pending',
  }) async {
    final response = await _apiClient.get(
      Endpoint.coachPurchases,
      queryParameters: {'status': status},
    );
    final payload = _extractList(response);
    return payload
        .map((item) => CoachPurchase.fromJson(item))
        .toList(growable: false);
  }

  Future<CoachPurchase> fetchPurchaseDetail(String id) async {
    final response = await _apiClient.get(
      Endpoint.coachPurchaseDetail(id.toString()),
    );
    final payload = _extractMap(response);
    return CoachPurchase.fromJson(payload);
  }

  Future<CoachPurchase> completePurchase({
    required String purchaseId,
    String? planId,
    CoachPlan? planPayload,
  }) async {
    final body = <String, dynamic>{};
    if (planId != null) body['plan_id'] = planId;
    if (planPayload != null) body['plan'] = planPayload.toJson();

    final response = await _apiClient.post(
      Endpoint.coachPurchaseComplete(purchaseId.toString()),
      data: body,
    );

    final payload = _extractMap(response);
    return CoachPurchase.fromJson(payload);
  }

  Future<List<TraineePurchaseNotification>> fetchNotifications() async {
    final response = await _apiClient.get(Endpoint.coachPurchaseNotifications);
    final payload = _extractList(response);
    return payload
        .map((item) => TraineePurchaseNotification.fromJson(item))
        .toList(growable: false);
  }

  Future<void> markNotificationRead(String id) async {
    await _apiClient.post(Endpoint.coachPurchaseNotificationRead(id));
  }

  List<Map<String, dynamic>> _extractList(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return (data['data'] as List).whereType<Map<String, dynamic>>().toList(
        growable: false,
      );
    }
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    return const [];
  }

  Map<String, dynamic> _extractMap(Response response) {
    final data = response.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(data['data'] as Map);
    }
    return Map<String, dynamic>.from(data as Map);
  }
}
