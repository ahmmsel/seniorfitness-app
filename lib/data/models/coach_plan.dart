class CoachPlan {
  final String? id;
  final int? coachProfileId;
  final String type;
  final String title;
  final String? description;
  final List<int> workoutIds;
  final List<int> mealIds;
  final List<PlanWorkout> workouts;
  final List<PlanMeal> meals;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? traineePlanId;

  const CoachPlan({
    this.id,
    this.coachProfileId,
    required this.type,
    required this.title,
    this.description,
    this.workoutIds = const [],
    this.mealIds = const [],
    this.workouts = const [],
    this.meals = const [],
    this.createdAt,
    this.updatedAt,
    this.traineePlanId,
  });

  factory CoachPlan.fromJson(Map<String, dynamic> json) {
    final workouts = _parseWorkoutList(json['workouts']);
    final meals = _parseMealList(json['meals']);
    return CoachPlan(
      id: json['id']?.toString(),
      coachProfileId: _toInt(json['coach_profile_id']),
      type:
          json['type']?.toString() ??
          json['plan_type']?.toString() ??
          'workout',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      workoutIds: _toIntList(
        json['workout_ids'],
      ).ifEmpty(workouts.map((w) => w.id).whereType<int>().toList()),
      mealIds: _toIntList(
        json['meal_ids'],
      ).ifEmpty(meals.map((m) => m.id).whereType<int>().toList()),
      workouts: workouts,
      meals: meals,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    final payload = <String, dynamic>{
      'type': type,
      'title': title,
      'description': description,
      'workout_ids': workoutIds.isNotEmpty
          ? workoutIds
          : workouts.map((w) => w.id).whereType<int>().toList(),
      'meal_ids': mealIds.isNotEmpty
          ? mealIds
          : meals.map((m) => m.id).whereType<int>().toList(),
    };
    if (traineePlanId != null) {
      payload['trainee_plan_id'] = traineePlanId;
    }
    return payload;
  }

  CoachPlan copyWith({
    String? id,
    int? coachProfileId,
    String? type,
    String? title,
    String? description,
    List<int>? workoutIds,
    List<int>? mealIds,
    List<PlanWorkout>? workouts,
    List<PlanMeal>? meals,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? traineePlanId,
  }) {
    return CoachPlan(
      id: id ?? this.id,
      coachProfileId: coachProfileId ?? this.coachProfileId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      workoutIds: workoutIds ?? this.workoutIds,
      mealIds: mealIds ?? this.mealIds,
      workouts: workouts ?? this.workouts,
      meals: meals ?? this.meals,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      traineePlanId: traineePlanId ?? this.traineePlanId,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static List<int> _toIntList(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value
          .map((item) => _toInt(item))
          .whereType<int>()
          .toList(growable: false);
    }
    return const [];
  }

  static List<PlanWorkout> _parseWorkoutList(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map<String, dynamic>>()
          .map(PlanWorkout.fromJson)
          .toList(growable: false);
    }
    return const [];
  }

  static List<PlanMeal> _parseMealList(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map<String, dynamic>>()
          .map(PlanMeal.fromJson)
          .toList(growable: false);
    }
    return const [];
  }
}

class PlanWorkout {
  final int? id;
  final String name;
  final String? description;

  const PlanWorkout({this.id, required this.name, this.description});

  factory PlanWorkout.fromJson(Map<String, dynamic> json) {
    return PlanWorkout(
      id: CoachPlan._toInt(json['id']),
      name: json['name']?.toString() ?? json['title']?.toString() ?? 'تمرين',
      description: json['description']?.toString(),
    );
  }
}

class PlanMeal {
  final int? id;
  final String name;
  final String? description;

  const PlanMeal({this.id, required this.name, this.description});

  factory PlanMeal.fromJson(Map<String, dynamic> json) {
    return PlanMeal(
      id: CoachPlan._toInt(json['id']),
      name: json['name']?.toString() ?? 'وجبة',
      description: json['description']?.toString(),
    );
  }
}

extension _ListUtils<E> on List<E> {
  List<E> ifEmpty(List<E> fallback) {
    return isEmpty ? fallback : this;
  }
}
