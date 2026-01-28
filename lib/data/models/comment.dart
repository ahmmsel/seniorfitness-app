import 'package:app/data/models/trainee_info.dart';

class Comment {
  final int id;
  final TraineeInfo trainee;
  final String comment;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.trainee,
    required this.comment,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as int,
      trainee: TraineeInfo.fromJson(json['trainee'] as Map<String, dynamic>),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
