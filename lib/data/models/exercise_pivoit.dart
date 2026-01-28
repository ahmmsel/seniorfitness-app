class ExercisePivot {
  final int sets;
  final int reps;

  ExercisePivot({required this.sets, required this.reps});

  factory ExercisePivot.fromJson(Map<String, dynamic> json) {
    return ExercisePivot(
      sets: _toInt(json['sets']),
      reps: _toInt(json['reps']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}
