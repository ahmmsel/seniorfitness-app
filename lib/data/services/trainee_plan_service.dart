import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/trainee_plan.dart';
import 'package:dio/dio.dart';

class TraineePlanApiException implements Exception {
  TraineePlanApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class TraineePlanService {
  TraineePlanService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<TraineePlan>> fetchPlans() async {
    try {
      final response = await _apiClient.get(Endpoint.traineePlans);
      final plansPayload = _extractPlans(response.data);
      return TraineePlan.fromJsonList(plansPayload);
    } on DioException catch (error) {
      throw TraineePlanApiException(
        _messageFromError(error, 'تعذر تحميل الخطط. يرجى المحاولة لاحقاً.'),
      );
    }
  }

  Future<TraineePlan> fetchPlan(String id) async {
    try {
      final response = await _apiClient.get(Endpoint.traineePlanById(id));
      final planPayload = _extractPlan(response.data);
      if (planPayload == null) {
        throw TraineePlanApiException('لم يتم العثور على الخطة المطلوبة.');
      }
      return TraineePlan.fromJson(planPayload);
    } on DioException catch (error) {
      throw TraineePlanApiException(
        _messageFromError(error, 'تعذر تحميل تفاصيل الخطة.'),
      );
    }
  }

  Future<TraineePlan?> fetchLatestPlan() async {
    final plans = await fetchPlans();
    if (plans.isEmpty) return null;
    plans.sort((a, b) {
      final right = b.purchasedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final left = a.purchasedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return right.compareTo(left);
    });
    return plans.first;
  }

  List<dynamic> _extractPlans(dynamic data) {
    if (data is Map<String, dynamic>) {
      final dataNode = data['data'];
      if (dataNode is Map<String, dynamic>) {
        final plans = dataNode['plans'];
        if (plans is List) return plans;
      }
      final directPlans = data['plans'];
      if (directPlans is List) return directPlans;
      if (data['data'] is List) {
        return (data['data'] as List);
      }
    }
    if (data is List) {
      return data;
    }
    return const [];
  }

  Map<String, dynamic>? _extractPlan(dynamic data) {
    if (data is Map<String, dynamic>) {
      final dataNode = data['data'];
      if (dataNode is Map<String, dynamic>) {
        final plan = dataNode['plan'];
        if (plan is Map<String, dynamic>) return plan;
      }
      final plan = data['plan'];
      if (plan is Map<String, dynamic>) return plan;
    }
    return null;
  }

  String _messageFromError(DioException error, String fallback) {
    final response = error.response;
    final status = response?.statusCode;

    if (status == 401) {
      return 'يرجى تسجيل الدخول لمتابعة هذه العملية.';
    }
    if (status == 404) {
      final detailMessage = _extractMessage(response?.data);
      if (detailMessage != null && detailMessage.isNotEmpty) {
        return detailMessage;
      }
      return 'لم يتم العثور على ملف المتدرب.';
    }
    if (status == 500) {
      return 'خطأ غير متوقع من الخادم.';
    }

    final messageFromBody = _extractMessage(response?.data);
    if (messageFromBody != null && messageFromBody.isNotEmpty) {
      return messageFromBody;
    }

    return fallback;
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        for (final entry in errors.entries) {
          final value = entry.value;
          if (value is List && value.isNotEmpty) {
            final first = value.first;
            if (first is String && first.isNotEmpty) {
              return first;
            }
          } else if (value is String && value.isNotEmpty) {
            return value;
          }
        }
      }
    } else if (data is List) {
      for (final item in data) {
        final message = _extractMessage(item);
        if (message != null && message.isNotEmpty) {
          return message;
        }
      }
    } else if (data is String && data.isNotEmpty) {
      return data;
    }
    return null;
  }
}
