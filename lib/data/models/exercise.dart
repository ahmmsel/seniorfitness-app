import 'package:app/data/models/exercise_pivoit.dart';

class Exercise {
  final int id;
  final String name;
  final String instructions;
  final String imageUrl;
  final ExercisePivot pivot;

  Exercise({
    required this.id,
    required this.name,
    required this.instructions,
    required this.imageUrl,
    required this.pivot,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'],
      name: json['name'],
      instructions: json['instructions'],
      imageUrl: json['image_url'] ?? "",
      pivot: ExercisePivot.fromJson(json['pivot']),
    );
  }
}
