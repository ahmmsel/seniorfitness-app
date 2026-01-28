import 'package:app/data/models/exercise.dart';

class Workout {
  final int id;
  final String slug;
  final String name;
  final String description;
  final String imageUrl;
  final bool isStarted;
  final List<Exercise> exercises;

  Workout({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.isStarted,
    required this.exercises,
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'],
      slug: json['slug'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['image_url'] ?? "",
      isStarted: json['is_started'],
      exercises: (json['exercises'] as List)
          .map((e) => Exercise.fromJson(e))
          .toList(),
    );
  }
}
