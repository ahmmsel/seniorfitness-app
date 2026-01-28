import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/challenge.dart';
import 'package:app/data/models/leaderboard.dart';
import 'package:dio/dio.dart';

class ChallengeApiException implements Exception {
  ChallengeApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ChallengeService {
  final ApiClient apiClient = ApiClient();

  Future<List<Challenge>> fetchChallenges() async {
    try {
      final response = await apiClient.get(Endpoint.challenges);

      final responseData = response.data;
      if (responseData is Map<String, dynamic>) {
        final challenges = Challenge.fromJsonList(
          responseData['challenges'] as List<dynamic>?,
        );
        return challenges;
      }

      if (responseData is List) {
        return Challenge.fromJsonList(responseData);
      }

      return const [];
    } on DioException catch (error) {
      throw ChallengeApiException(
        _messageFromError(error, 'تعذر تحميل قائمة التحديات.'),
      );
    }
  }

  Future<Challenge> fetchChallenge(String challengeId) async {
    try {
      final response = await apiClient.get(
        '${Endpoint.challenges}/$challengeId',
      );

      final responseData = response.data;
      if (responseData is Map<String, dynamic>) {
        return Challenge.fromJson(responseData, isDetail: true);
      }

      throw ChallengeApiException('استجابة غير متوقعة من الخادم.');
    } on DioException catch (error) {
      throw ChallengeApiException(
        _messageFromError(error, 'تعذر تحميل بيانات التحدي.'),
      );
    }
  }

  Future<void> joinChallenge(String challengeId) async {
    try {
      await apiClient.post('${Endpoint.challenges}/$challengeId/join');
    } on DioException catch (error) {
      throw ChallengeApiException(
        _messageFromError(error, 'تعذر الانضمام إلى التحدي.'),
      );
    }
  }

  Future<void> markDayCompleted(String challengeId, int day) async {
    try {
      final data = {'day_number': day};

      await apiClient.post(
        '${Endpoint.challenges}/$challengeId/complete-day',
        data: data,
      );
    } on DioException catch (error) {
      throw ChallengeApiException(
        _messageFromError(error, 'تعذر تسجيل إكمال اليوم.'),
      );
    }
  }

  Future<List<Leaderboard>> fetchLeaderboard(String challengeId) async {
    try {
      final response = await apiClient.get(
        '${Endpoint.challenges}/$challengeId/leaderboard',
      );

      final responseData = response.data;
      if (responseData is Map<String, dynamic>) {
        final leaderboard = Leaderboard.fromJsonList(
          responseData['leaderboard'] as List?,
        );
        return leaderboard;
      }

      if (responseData is List) {
        return Leaderboard.fromJsonList(responseData);
      }

      return const [];
    } on DioException catch (error) {
      throw ChallengeApiException(
        _messageFromError(error, 'تعذر تحميل لوحة المتصدرين.'),
      );
    }
  }

  String _messageFromError(DioException error, String fallback) {
    final response = error.response;
    final status = response?.statusCode;

    if (status == 401) {
      return 'يرجى تسجيل الدخول لمتابعة هذه العملية.';
    }
    if (status == 403) {
      return 'لا تملك صلاحية لتنفيذ هذه العملية.';
    }
    if (status == 404) {
      return 'التحدي غير متاح أو تم حذفه.';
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
