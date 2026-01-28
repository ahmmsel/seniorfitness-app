import 'package:bloc/bloc.dart';
import 'package:app/data/models/workout_progress.dart';
import 'package:app/data/services/workout_service.dart';
import 'package:app/blocs/workout/workout_state.dart';
import 'dart:async';

class WorkoutCubit extends Cubit<WorkoutState> {
  WorkoutCubit({WorkoutService? service})
    : _service = service ?? WorkoutService(),
      super(const WorkoutState());

  final WorkoutService _service;

  Future<void> fetchWorkout(String slug) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final workout = await _service.fetchWorkout(slug);
      // fetch completed sessions in background
      unawaited(
        _service
            .fetchCompletedSessions(slug)
            .then((r) {
              if (!isClosed) {
                emit(state.copyWith(completedResponse: r));
              }
            })
            .catchError((_) {}),
      );

      // if workout started, fetch progress
      if (workout.isStarted) {
        final progress = await _service.fetchProgress(workout.slug);
        emit(
          state.copyWith(
            isLoading: false,
            workout: workout,
            progress: progress,
            isStarting: false,
          ),
        );
      } else {
        emit(
          state.copyWith(isLoading: false, workout: workout, isStarting: false),
        );
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> refreshProgress(String slug) async {
    // Silent refresh without loading indicator
    try {
      final progress = await _service.fetchProgress(slug);
      if (!isClosed) {
        emit(state.copyWith(progress: progress));
      }
    } catch (e) {
      // Silently fail on background refresh
    }
  }

  Future<void> startWorkout(String slug) async {
    emit(
      state.copyWith(
        isStarting: true,
        errorMessage: null,
        successMessage: null,
      ),
    );
    try {
      final ok = await _service.startWorkout(slug);
      if (ok) {
        // Re-fetch complete workout data with progress
        final workout = await _service.fetchWorkout(slug);
        final progress = await _service.fetchProgress(slug);
        emit(
          state.copyWith(
            isStarting: false,
            workout: workout,
            progress: progress,
            successMessage: 'تم بدء التمرين',
          ),
        );
      } else {
        emit(
          state.copyWith(isStarting: false, errorMessage: 'فشل في بدء التمرين'),
        );
      }
    } catch (e) {
      emit(state.copyWith(isStarting: false, errorMessage: e.toString()));
    }
  }

  Future<LogResult> logExercise(
    String slug,
    int exerciseId, {
    required int reps,
    required double weight,
  }) async {
    final logging = Set<int>.from(state.loggingIds)..add(exerciseId);
    emit(state.copyWith(loggingIds: logging, errorMessage: null));
    try {
      final result = await _service.logExerciseCompletion(
        slug,
        exerciseId,
        reps: reps,
        weight: weight,
      );

      // Refresh complete workout and progress data
      final workout = await _service.fetchWorkout(slug);
      final progress = await _service.fetchProgress(slug);
      final newLogging = Set<int>.from(state.loggingIds)..remove(exerciseId);

      // Check if workout is now completed - refresh completed sessions
      if (progress.status == WorkoutStatus.completed) {
        try {
          final completedResponse = await _service.fetchCompletedSessions(slug);
          emit(
            state.copyWith(
              workout: workout,
              progress: progress,
              loggingIds: newLogging,
              completedResponse: completedResponse,
            ),
          );
        } catch (_) {
          // If fetching completed sessions fails, still update the workout/progress
          emit(
            state.copyWith(
              workout: workout,
              progress: progress,
              loggingIds: newLogging,
            ),
          );
        }
      } else {
        emit(
          state.copyWith(
            workout: workout,
            progress: progress,
            loggingIds: newLogging,
          ),
        );
      }
      return result;
    } catch (e) {
      final newLogging = Set<int>.from(state.loggingIds)..remove(exerciseId);
      emit(state.copyWith(loggingIds: newLogging, errorMessage: e.toString()));
      rethrow;
    }
  }

  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }

  void clearSuccess() {
    emit(state.copyWith(successMessage: null));
  }
}
