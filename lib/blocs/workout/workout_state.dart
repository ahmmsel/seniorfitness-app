import 'package:app/data/models/workout.dart';
import 'package:app/data/models/workout_progress.dart';
import 'package:equatable/equatable.dart';

class WorkoutState extends Equatable {
  final bool isLoading;
  final bool isStarting; // Track start workout operation separately
  final Workout? workout;
  final WorkoutProgress? progress;
  final Map<String, dynamic>? completedResponse;
  final String? errorMessage;
  final String? successMessage;
  final Set<int> loggingIds;

  const WorkoutState({
    this.isLoading = false,
    this.isStarting = false,
    this.workout,
    this.progress,
    this.completedResponse,
    this.errorMessage,
    this.successMessage,
    this.loggingIds = const {},
  });

  WorkoutState copyWith({
    bool? isLoading,
    bool? isStarting,
    Workout? workout,
    WorkoutProgress? progress,
    Map<String, dynamic>? completedResponse,
    String? errorMessage,
    String? successMessage,
    Set<int>? loggingIds,
  }) {
    return WorkoutState(
      isLoading: isLoading ?? this.isLoading,
      isStarting: isStarting ?? this.isStarting,
      workout: workout ?? this.workout,
      progress: progress ?? this.progress,
      completedResponse: completedResponse ?? this.completedResponse,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      loggingIds: loggingIds ?? this.loggingIds,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isStarting,
    workout,
    progress,
    completedResponse,
    errorMessage,
    successMessage,
    loggingIds,
  ];
}
