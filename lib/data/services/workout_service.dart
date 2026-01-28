import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/workout.dart';
import 'package:app/data/models/workout_progress.dart';
import 'package:dio/dio.dart';

/// Service responsible for fetching workouts and logging exercise completion.
class WorkoutService {
  final ApiClient _apiClient;

  /// Creates a [WorkoutService]. You can provide a custom [ApiClient]
  /// for testing or configuration; otherwise a default instance is used.
  WorkoutService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  /// Fetch list of workouts for selection screens.
  Future<List<Workout>> fetchWorkouts({
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _apiClient.get(
        Endpoint.workouts,
        queryParameters: queryParameters,
      );
      final status = response.statusCode ?? 0;
      if (status == 403) {
        final body = response.data;
        throw WorkoutServiceException(
          'Forbidden (403) when fetching workouts. Response: $body',
          null,
        );
      }

      final data = response.data;
      if (data is Map<String, dynamic> && data['data'] is List) {
        return (data['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(Workout.fromJson)
            .toList(growable: false);
      }
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(Workout.fromJson)
            .toList(growable: false);
      }
      return const [];
    } catch (e) {
      if (e is WorkoutServiceException) rethrow;
      throw WorkoutServiceException('Failed to fetch workouts list', e);
    }
  }

  /// Fetch a workout by its slug.
  ///
  /// Throws [WorkoutServiceException] on failure.
  Future<Workout> fetchWorkout(String workoutSlug) async {
    try {
      final response = await _apiClient.get(
        '${Endpoint.workouts}/$workoutSlug',
      );

      final responseData = response.data;
      if (responseData == null || responseData['data'] == null) {
        throw WorkoutServiceException(
          'Unexpected response while fetching workout',
          responseData,
        );
      }

      return Workout.fromJson(responseData['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      throw WorkoutServiceException(errorMessage, e);
    } catch (e) {
      if (e is WorkoutServiceException) rethrow;
      throw WorkoutServiceException('Failed to fetch workout: $workoutSlug', e);
    }
  }

  /// Log completion of an exercise. Returns `true` when the server acknowledges
  /// the log. Returns a [LogResult] parsed from the backend response.
  ///
  /// Throws [WorkoutServiceException] on failure.
  Future<LogResult> logExerciseCompletion(
    String workoutSlug,
    int exerciseId, {
    required int reps,
    required double weight,
  }) async {
    try {
      final endpoint =
          '${Endpoint.workouts}/$workoutSlug/exercises/$exerciseId/log';

      final payload = {'reps': reps, 'weight': weight};

      final response = await _apiClient.post(endpoint, data: payload);

      final responseData = response.data;
      if (responseData == null) {
        throw WorkoutServiceException(
          'Empty response when logging exercise',
          null,
        );
      }

      return LogResult.fromJson(responseData as Map<String, dynamic>);
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      throw WorkoutServiceException(errorMessage, e);
    } catch (e) {
      throw WorkoutServiceException('Failed to log exercise completion', e);
    }
  }

  /// Start a workout. Calls `/workouts/{workoutSlug}/start`.
  /// Returns `true` when the server responds with a successful status.
  Future<bool> startWorkout(String workoutSlug) async {
    try {
      final endpoint = '${Endpoint.workouts}/$workoutSlug/start';
      final response = await _apiClient.post(endpoint);

      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 300) return true;

      // Print error details when status is not successful
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('❌ START WORKOUT FAILED - Non-2xx Status');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Endpoint: $endpoint');
      print('Status Code: ${response.statusCode}');
      print('Status Message: ${response.statusMessage}');
      print('Response Data: ${response.data}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      throw WorkoutServiceException(
        'Failed to start workout: ${response.statusMessage ?? 'unknown'}',
        response.data,
      );
    } on DioException catch (e) {
      // Print complete DioException details
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('🔥 START WORKOUT - DioException');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Error Type: ${e.type}');
      print('Error Message: ${e.message}');
      print('Request Path: ${e.requestOptions.path}');
      print('Request Method: ${e.requestOptions.method}');
      print('Status Code: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');
      print('Response Headers: ${e.response?.headers}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      final errorMessage = _extractErrorMessage(e);
      throw WorkoutServiceException(errorMessage, e);
    } catch (e) {
      // Print generic error
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('⚠️ START WORKOUT - Generic Error');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Error: $e');
      print('Error Type: ${e.runtimeType}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      throw WorkoutServiceException('$e', e);
    }
  }

  /// Fetch current progress for a workout.
  Future<WorkoutProgress> fetchProgress(String workoutSlug) async {
    try {
      final endpoint = '${Endpoint.workouts}/$workoutSlug/progress';
      final response = await _apiClient.get(endpoint);

      final responseData = response.data;
      if (responseData == null) {
        throw WorkoutServiceException('Empty progress response', null);
      }

      return WorkoutProgress.fromJson(responseData as Map<String, dynamic>);
    } on DioException catch (e) {
      final errorMessage = _extractErrorMessage(e);
      throw WorkoutServiceException(errorMessage, e);
    } catch (e) {
      if (e is WorkoutServiceException) rethrow;
      throw WorkoutServiceException('Failed to fetch workout progress', e);
    }
  }

  /// Fetch a completed workout if one exists for the given slug.
  ///
  /// Returns the completed `Workout` or `null` when no completed workout
  /// exists (404 or empty response).
  Future<Workout?> fetchCompletedWorkout(String workoutSlug) async {
    try {
      final endpoint = '${Endpoint.workouts}/$workoutSlug/completed';
      final response = await _apiClient.get(endpoint);

      final responseData = response.data;
      if (responseData == null || responseData['data'] == null) return null;

      return Workout.fromJson(responseData['data'] as Map<String, dynamic>);
    } catch (e) {
      // If the completed endpoint is not present or returns an error,
      // treat it as "no completed workout" for UI purposes.
      return null;
    }
  }

  /// Fetch raw completed-workouts response (used to display summary lists).
  /// Returns the raw response map when available, otherwise `null`.
  Future<Map<String, dynamic>?> fetchCompletedSessions(
    String workoutSlug,
  ) async {
    try {
      final endpoint = '${Endpoint.workouts}/$workoutSlug/completed';
      final response = await _apiClient.get(endpoint);

      final responseData = response.data;
      if (responseData == null) return null;

      // Return the raw map so UI can render summary arrays like {"workouts": [...]}.
      if (responseData is Map<String, dynamic>) return responseData;
      return Map<String, dynamic>.from(responseData as Map);
    } catch (e) {
      return null;
    }
  }

  /// Extract user-friendly error message from DioException
  String _extractErrorMessage(DioException error) {
    final response = error.response;

    // Print complete error details to terminal
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔴 WORKOUT SERVICE ERROR');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('Error Type: ${error.type}');
    print('Error Message: ${error.message}');
    print('Status Code: ${response?.statusCode}');
    print('Status Message: ${response?.statusMessage}');
    print('Request Path: ${error.requestOptions.path}');
    print('Request Method: ${error.requestOptions.method}');
    print('Response Headers: ${response?.headers}');
    print('Response Data: ${response?.data}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    // Return the raw error message from DioException
    if (error.message != null && error.message!.isNotEmpty) {
      return error.message!;
    }

    if (response == null) {
      return 'خطأ في الاتصال بالخادم';
    }

    final data = response.data;
    if (data is Map<String, dynamic>) {
      // Handle 422 ValidationException with errors object
      if (response.statusCode == 422) {
        final errors = data['errors'];
        if (errors is Map<String, dynamic>) {
          // Get first error message from errors object
          final firstKey = errors.keys.firstOrNull;
          if (firstKey != null) {
            final messages = errors[firstKey];
            if (messages is List && messages.isNotEmpty) {
              return messages[0].toString();
            }
          }
        }

        // Fallback to main message for 422 errors
        final message = data['message'];
        if (message != null && message.toString().isNotEmpty) {
          final messageStr = message.toString();
          // Skip generic validation message, use fallback instead
          if (messageStr != 'The given data was invalid.') {
            return messageStr;
          }
        }
      }

      // Handle 403 AuthorizationException or 404 ModelNotFoundException
      final message = data['message'];
      if (message != null && message.toString().isNotEmpty) {
        return message.toString();
      }
    }

    // Fallback to generic error
    return 'حدث خطأ ما. الرجاء المحاولة مرة أخرى';
  }
}

/// Thrown when [WorkoutService] encounters an error.
class WorkoutServiceException implements Exception {
  final String message;
  final Object? cause;

  WorkoutServiceException(this.message, [this.cause]);

  @override
  String toString() => message;
}

/// Result returned by the backend when logging an exercise set.
class LogResult {
  final String message;
  final int setNumber;
  final int remainingSets;

  LogResult({
    required this.message,
    required this.setNumber,
    required this.remainingSets,
  });

  factory LogResult.fromJson(Map<String, dynamic> json) {
    return LogResult(
      message: json['message'] ?? '',
      setNumber: json['set_number'] ?? 0,
      remainingSets: json['remaining_sets'] ?? 0,
    );
  }
}
