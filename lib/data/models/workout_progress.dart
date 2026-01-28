enum WorkoutStatus { inProgress, completed }

WorkoutStatus _statusFromString(String? s) {
  switch (s) {
    case 'completed':
      return WorkoutStatus.completed;
    case 'in_progress':
    default:
      return WorkoutStatus.inProgress;
  }
}

class ExerciseProgress {
  final int id;
  final String name;
  int requiredSets;
  int loggedSets;
  int remainingSets;
  bool completed;

  ExerciseProgress({
    required this.id,
    required this.name,
    required this.requiredSets,
    required this.loggedSets,
    required this.remainingSets,
    required this.completed,
  });

  factory ExerciseProgress.fromJson(Map<String, dynamic> json) {
    return ExerciseProgress(
      id: json['id'],
      name: json['name'] ?? '',
      requiredSets: _toInt(json['required_sets']),
      loggedSets: _toInt(json['logged_sets']),
      remainingSets: _toInt(json['remaining_sets']),
      completed: json['completed'] ?? false,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class WorkoutProgress {
  final WorkoutStatus status;
  final String? startedAt;
  final String? completedAt;
  final int completionPercent;
  final bool canRestart;
  final List<ExerciseProgress> exercises;

  WorkoutProgress({
    required this.status,
    this.startedAt,
    this.completedAt,
    required this.completionPercent,
    required this.canRestart,
    required this.exercises,
  });

  factory WorkoutProgress.fromJson(Map<String, dynamic> json) {
    return WorkoutProgress(
      status: _statusFromString(json['status'] as String?),
      startedAt: json['started_at'] as String?,
      completedAt: json['completed_at'] as String?,
      completionPercent: _toInt(json['completion_percent']),
      canRestart: json['can_restart'] ?? false,
      exercises:
          (json['exercises'] as List?)
              ?.map((e) => ExerciseProgress.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  ExerciseProgress? exerciseById(int id) {
    try {
      return exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
