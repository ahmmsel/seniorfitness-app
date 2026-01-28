import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/profile_summary.dart';
import 'package:app/data/models/trainee.dart';
import 'package:dio/dio.dart';

class TraineeService {
  Future<void> createTraineeProfile(Trainee trainee) async {
    try {
      await ApiClient().post(Endpoint.traineeProfile, data: trainee.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchTraineeProfile() async {
    try {
      final response = await ApiClient().get(Endpoint.traineeProfile);

      final responseData = response.data;

      return responseData['profile'];
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchProfileSummary() async {
    try {
      final response = await ApiClient().get(Endpoint.traineeProfile);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      // If backend returned something unexpected, wrap it into a map
      return {'profile': data};
    } catch (e) {
      rethrow;
    }
  }

  /// Typed version that parses the response into [ProfileSummary].
  Future<ProfileSummary> fetchProfileSummaryModel() async {
    try {
      final response = await ApiClient().get(Endpoint.traineeProfile);
      final data = response.data as Map<String, dynamic>? ?? {};
      return ProfileSummary.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ProfileSummary> updateTraineeProfile({
    double? height,
    double? weight,
    String? goal,
    String? activityLevel,
    String? medicalConditions,
    String? injuries,
    String? preferredWorkoutTime,
    String? dietaryPreferences,
    int? targetId,
    String? profileImagePath,
    String? profileImageName,
  }) async {
    try {
      // Build a map of provided fields
      final Map<String, dynamic> payload = {};
      void add(String key, dynamic value) {
        if (value != null) payload[key] = value;
      }

      add('height', height?.toString());
      add('weight', weight?.toString());
      add('goal', goal);
      add('activity_level', activityLevel);
      add('medical_conditions', medicalConditions);
      add('injuries', injuries);
      add('preferred_workout_time', preferredWorkoutTime);
      add('dietary_preferences', dietaryPreferences);
      add('target_id', targetId);

      if (profileImagePath != null && profileImagePath.isNotEmpty) {
        // send multipart form
        final fileName =
            profileImageName ??
            profileImagePath.split('/').where((p) => p.isNotEmpty).last;
        payload['profile_image'] = await MultipartFile.fromFile(
          profileImagePath,
          filename: fileName,
        );
        // include _method override for PUT if backend expects form PUT via POST
        payload['_method'] = 'PUT';

        final formData = FormData.fromMap(payload);
        final response = await ApiClient().put(
          Endpoint.traineeProfile,
          data: formData,
          options: Options(contentType: 'multipart/form-data'),
        );
        final data = response.data as Map<String, dynamic>? ?? {};
        return ProfileSummary.fromJson(data);
      }

      // send JSON PUT when no file
      final response = await ApiClient().put(
        Endpoint.traineeProfile,
        data: payload,
        options: Options(contentType: 'application/json'),
      );
      final data = response.data as Map<String, dynamic>? ?? {};
      return ProfileSummary.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch the trainee's latest started workout log (progress summary).
  /// Returns the raw `workout_log` map when available, otherwise `null`.
  /// Returns `null` if the workout is completed (completion_percent >= 100).
  Future<Map<String, dynamic>?> fetchLatestWorkoutLog() async {
    try {
      final response = await ApiClient().get(
        Endpoint.traineeLatestWorkoutProgress,
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) return null;

      // Common shapes handled by backends:
      // 1. { data: { workout_log: { ... } } }
      // 2. { workout_log: { ... } }
      // 3. { data: { ...workout_log fields... } } (sometimes backend nests differently)
      // 4. { data: [ { workout_log: { ... } } ] }

      Map<String, dynamic>? workoutLog;

      // Case 1 & 3: data['data'] is a Map
      final dynamic inner = data['data'];
      if (inner is Map<String, dynamic>) {
        if (inner['workout_log'] is Map<String, dynamic>) {
          workoutLog = inner['workout_log'] as Map<String, dynamic>?;
        }
        // Maybe the API returned the workout object directly inside data
        // e.g. { data: { id: 1, workout_name: ... } }
        final containsWorkoutKeys =
            inner.containsKey('workout_name') ||
            inner.containsKey('workout_id') ||
            inner.containsKey('exercises');
        if (containsWorkoutKeys) {
          workoutLog = inner.cast<String, dynamic>();
        }
      }

      // Case 2: top-level workout_log
      if (workoutLog == null && data['workout_log'] is Map<String, dynamic>) {
        workoutLog = data['workout_log'] as Map<String, dynamic>?;
      }

      // Case 4: data is a list container
      if (workoutLog == null && inner is List && inner.isNotEmpty) {
        final first = inner.first;
        if (first is Map<String, dynamic>) {
          if (first['workout_log'] is Map<String, dynamic>) {
            workoutLog = first['workout_log'] as Map<String, dynamic>?;
          }
          final containsWorkoutKeys =
              first.containsKey('workout_name') ||
              first.containsKey('workout_id') ||
              first.containsKey('exercises');
          if (containsWorkoutKeys) workoutLog = first.cast<String, dynamic>();
        }
      }

      // Filter out completed workouts (completion_percent >= 100)
      if (workoutLog != null) {
        final completionPercent = workoutLog['completion_percent'];
        if (completionPercent is num && completionPercent >= 100) {
          return null;
        }
      }

      return workoutLog;
    } catch (e) {
      // On any failure, surface null so UI can treat as "no active workout".
      return null;
    }
  }
}
