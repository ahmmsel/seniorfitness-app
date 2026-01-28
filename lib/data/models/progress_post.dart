import 'package:app/data/models/trainee_info.dart';

class ProgressPost {
  final int id;
  final TraineeInfo trainee;
  final String? description;
  final double distance;
  final int timeSeconds;
  final double pace;
  final int calories;
  final int steps;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final DateTime createdAt;

  ProgressPost({
    required this.id,
    required this.trainee,
    this.description,
    required this.distance,
    required this.timeSeconds,
    required this.pace,
    required this.calories,
    required this.steps,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    required this.createdAt,
  });

  factory ProgressPost.fromJson(Map<String, dynamic> json) {
    return ProgressPost(
      id: json['id'] as int,
      trainee: TraineeInfo.fromJson(json['trainee'] as Map<String, dynamic>),
      description: json['description'] as String?,
      distance: (json['distance'] as num).toDouble(),
      timeSeconds: json['time_seconds'] as int,
      pace: (json['pace'] as num).toDouble(),
      calories: json['calories'] as int,
      steps: json['steps'] as int,
      likesCount: json['likes_count'] as int,
      commentsCount: json['comments_count'] as int,
      isLiked: json['is_liked'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  String get formattedDuration {
    final hours = timeSeconds ~/ 3600;
    final minutes = (timeSeconds % 3600) ~/ 60;
    final seconds = timeSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedDistance {
    return distance.toStringAsFixed(2);
  }

  String get formattedPace {
    final paceMinutes = pace.floor();
    final paceSeconds = ((pace - paceMinutes) * 60).round();
    return '$paceMinutes:${paceSeconds.toString().padLeft(2, '0')}';
  }

  ProgressPost copyWith({bool? isLiked, int? likesCount, int? commentsCount}) {
    return ProgressPost(
      id: id,
      trainee: trainee,
      description: description,
      distance: distance,
      timeSeconds: timeSeconds,
      pace: pace,
      calories: calories,
      steps: steps,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      createdAt: createdAt,
    );
  }
}
