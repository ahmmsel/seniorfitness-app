import 'dart:convert';

import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/purchase.dart';
import 'package:dio/dio.dart';

class PurchaseService {
  PurchaseService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Purchase a coach package
  ///
  /// Throws [DioException] with appropriate status codes:
  /// - 422: Validation error or service error
  /// - 403: Unauthorized (not a trainee)
  /// - 500: Payment creation failed
  Future<PurchaseResponse> purchasePackage({
    required int coachProfileId,
    required String planType,
  }) async {
    final request = PurchaseRequest(
      coachProfileId: coachProfileId,
      planType: planType,
    );

    final payload = request.toJson();

    // Debug: print outgoing json payload
    try {
      // ignore: avoid_print
      print('PurchaseService -> payload: $payload');
    } catch (_) {}

    final response = await _apiClient.post(
      Endpoint.purchases,
      // Ensure we send a JSON string to avoid any automatic form-encoding
      data: jsonEncode(payload),
      options: Options(contentType: Headers.jsonContentType),
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return PurchaseResponse.fromJson(data);
    }

    // If server returned wrapped data like {"data": {...}}
    if (data is Map && data['data'] is Map<String, dynamic>) {
      return PurchaseResponse.fromJson(Map<String, dynamic>.from(data['data']));
    }

    throw DioException(
      requestOptions: response.requestOptions,
      error: 'Unexpected response format',
    );
  }
}
