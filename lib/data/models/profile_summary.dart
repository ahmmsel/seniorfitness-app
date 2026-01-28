import 'package:app/data/models/badge.dart';

class ProfileSummary {
  final Profile profile;
  final User user;
  final int totalExercisesFinished;
  final int totalBadges;
  final List<UserBadge> badges;
  final Target? todayTarget;

  ProfileSummary({
    required this.profile,
    required this.user,
    required this.totalExercisesFinished,
    required this.totalBadges,
    required this.badges,
    required this.todayTarget,
  });

  factory ProfileSummary.fromJson(Map<String, dynamic> json) {
    return ProfileSummary(
      profile: Profile.fromJson(json['profile'] ?? {}),
      user: User.fromJson(json['user'] ?? {}),
      totalExercisesFinished: json['total_exercises_finished'] ?? 0,
      totalBadges: json['total_badges'] ?? 0,
      badges:
          (json['badges'] as List?)
              ?.map((b) => UserBadge.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      todayTarget: json['today_target'] != null
          ? Target.fromJson(json['today_target'])
          : null,
    );
  }
}

class Profile {
  final int id;
  final int userId;
  final double? height;
  final double? weight;
  final int? age;
  final String? gender;
  final String? activityLevel;
  final String? goal;
  final String? level;
  final String? medicalConditions;
  final String? injuries;
  final String? preferredWorkoutTime;
  final String? dietaryPreferences;
  final String? bodyType;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Target? target;
  final List<UserBadge> badges;
  final String? profileImage;

  Profile({
    required this.id,
    required this.userId,
    this.height,
    this.weight,
    this.age,
    this.gender,
    this.activityLevel,
    this.goal,
    this.level,
    this.medicalConditions,
    this.injuries,
    this.preferredWorkoutTime,
    this.dietaryPreferences,
    this.bodyType,
    this.createdAt,
    this.updatedAt,
    this.target,
    required this.badges,
    this.profileImage,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    DateTime? parseDt(String? s) {
      if (s == null) return null;
      try {
        return DateTime.parse(s);
      } catch (_) {
        return null;
      }
    }

    int? parseInt(dynamic value, [String? fieldName]) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed == null) {
          // ignore: avoid_print
          print(
            'Profile.parseInt: Failed to parse "$value" as int for field: $fieldName',
          );
        }
        return parsed;
      }
      if (value is num) return value.toInt();
      // ignore: avoid_print
      print(
        'Profile.parseInt: Unexpected type ${value.runtimeType} for field: $fieldName, value: $value',
      );
      return null;
    }

    double? parseDouble(dynamic value, [String? fieldName]) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed == null) {
          // ignore: avoid_print
          print(
            'Profile.parseDouble: Failed to parse "$value" as double for field: $fieldName',
          );
        }
        return parsed;
      }
      if (value is num) return value.toDouble();
      return null;
    }

    String? parseImage() {
      final raw = json['profile_image'] ?? json['profile_image_url'];
      if (raw is String && raw.isNotEmpty) {
        return raw;
      }
      return null;
    }

    return Profile(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      height: parseDouble(json['height'], 'height'),
      weight: parseDouble(json['weight'], 'weight'),
      age: parseInt(json['age'], 'age'),
      gender: json['gender'],
      activityLevel: json['activity_level'],
      goal: json['goal'],
      level: json['level'],
      bodyType: json['body_type'],
      createdAt: parseDt(json['created_at']),
      updatedAt: parseDt(json['updated_at']),
      medicalConditions: json['medical_conditions']?.toString(),
      injuries: json['injuries']?.toString(),
      preferredWorkoutTime: json['preferred_workout_time']?.toString(),
      dietaryPreferences: json['dietary_preferences']?.toString(),
      target: json['target'] != null ? Target.fromJson(json['target']) : null,
      badges:
          (json['badges'] as List?)
              ?.map((b) => UserBadge.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      profileImage: parseImage(),
    );
  }
}

class Target {
  final int id;
  final int? traineeId;
  final int? traineeProfileId;
  final String? targetDate;
  final int? tdee;
  final int? targetCalories;
  final int? targetProtein;
  final int? targetCarbs;
  final int? targetFats;
  final int? targetSteps;
  final double? targetWaterLiters;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Target({
    required this.id,
    this.traineeId,
    this.traineeProfileId,
    this.targetDate,
    this.tdee,
    this.targetCalories,
    this.targetProtein,
    this.targetCarbs,
    this.targetFats,
    this.targetSteps,
    this.targetWaterLiters,
    this.createdAt,
    this.updatedAt,
  });

  factory Target.fromJson(Map<String, dynamic> json) {
    DateTime? parseDt(String? s) {
      if (s == null) return null;
      try {
        return DateTime.parse(s);
      } catch (_) {
        return null;
      }
    }

    int? parseInt(dynamic value, [String? fieldName]) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed == null) {
          // ignore: avoid_print
          print(
            'Target.parseInt: Failed to parse "$value" as int for field: $fieldName',
          );
        }
        return parsed;
      }
      if (value is num) return value.toInt();
      // ignore: avoid_print
      print(
        'Target.parseInt: Unexpected type ${value.runtimeType} for field: $fieldName, value: $value',
      );
      return null;
    }

    double? parseDouble(dynamic value, [String? fieldName]) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed == null) {
          // ignore: avoid_print
          print(
            'Target.parseDouble: Failed to parse "$value" as double for field: $fieldName',
          );
        }
        return parsed;
      }
      if (value is num) return value.toDouble();
      return null;
    }

    return Target(
      id: json['id'] ?? 0,
      traineeId: parseInt(json['trainee_id'], 'trainee_id'),
      traineeProfileId: parseInt(
        json['trainee_profile_id'],
        'trainee_profile_id',
      ),
      targetDate: json['target_date'],
      tdee: parseInt(json['tdee'], 'tdee'),
      targetCalories: parseInt(json['target_calories'], 'target_calories'),
      targetProtein: parseInt(json['target_protein'], 'target_protein'),
      targetCarbs: parseInt(json['target_carbs'], 'target_carbs'),
      targetFats: parseInt(json['target_fats'], 'target_fats'),
      targetSteps: parseInt(json['target_steps'], 'target_steps'),
      targetWaterLiters: parseDouble(
        json['target_water_liters'],
        'target_water_liters',
      ),
      createdAt: parseDt(json['created_at']),
      updatedAt: parseDt(json['updated_at']),
    );
  }
}

class User {
  final int id;
  final String? name;
  final String? email;
  final String? profileImage;

  User({required this.id, this.name, this.email, this.profileImage});

  factory User.fromJson(Map<String, dynamic> json) {
    final image = json['profile_image'] ?? json['profile_image_url'];
    return User(
      id: json['id'] ?? 0,
      name: json['name'],
      email: json['email'],
      profileImage: image is String ? image : null,
    );
  }
}
