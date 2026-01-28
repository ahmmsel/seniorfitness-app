import 'dart:convert';

class TraineePlan {
  final int id;
  final String? type;
  final String title;
  final String? description;
  final String? imageUrl;
  final String? slug;
  final TraineePlanCoach? coach;
  final List<TraineePlanItem> workouts;
  final List<TraineePlanItem> meals;
  final TraineePlanPivot? pivot;

  const TraineePlan({
    required this.id,
    this.type,
    required this.title,
    this.description,
    this.imageUrl,
    this.slug,
    this.coach,
    this.workouts = const [],
    this.meals = const [],
    this.pivot,
  });

  DateTime? get purchasedAt => pivot?.purchasedAt;

  factory TraineePlan.fromJson(Map<String, dynamic> json) {
    return TraineePlan(
      id: _asInt(json['id']),
      type: _asNullableString(json['type']),
      title: _asNullableString(json['title']) ?? '',
      description: _asNullableString(json['description']),
      imageUrl: _asNullableString(json['image_url'] ?? json['image']),
      coach: _parseCoach(json['coach']),
      workouts: _parseItems(json['workouts']),
      meals: _parseItems(json['meals']),
      pivot: _parsePivot(json['pivot']),
    );
  }

  static List<TraineePlan> fromJsonList(List<dynamic>? list) {
    if (list == null) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(TraineePlan.fromJson)
        .toList(growable: false);
  }

  static TraineePlanCoach? _parseCoach(dynamic value) {
    if (value is Map<String, dynamic>) {
      return TraineePlanCoach.fromJson(value);
    }
    return null;
  }

  static List<TraineePlanItem> _parseItems(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map<String, dynamic>>()
          .map(TraineePlanItem.fromJson)
          .toList(growable: false);
    }
    return const [];
  }

  static TraineePlanPivot? _parsePivot(dynamic value) {
    if (value is Map<String, dynamic>) {
      return TraineePlanPivot.fromJson(value);
    }
    return null;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    final asString = value.toString();
    return asString.isEmpty ? null : asString;
  }
}

class TraineePlanCoach {
  final int? id;
  final int? userId;
  final String? name;
  final String? imageUrl;

  const TraineePlanCoach({this.id, this.userId, this.name, this.imageUrl});

  factory TraineePlanCoach.fromJson(Map<String, dynamic> json) {
    return TraineePlanCoach(
      id: TraineePlan._asInt(json['id']),
      userId: json['user_id'] != null
          ? TraineePlan._asInt(json['user_id'])
          : null,
      name: TraineePlan._asNullableString(json['name']),
      imageUrl: TraineePlan._asNullableString(
        json['profile_image_url'] ??
            json['image_url'] ??
            json['image'] ??
            json['avatar'],
      ),
    );
  }
}

class TraineePlanItem {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String? slug;

  const TraineePlanItem({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.slug,
  });

  factory TraineePlanItem.fromJson(Map<String, dynamic> json) {
    return TraineePlanItem(
      id: TraineePlan._asInt(json['id']),
      name: TraineePlan._asNullableString(json['name']) ?? '',
      description:
          TraineePlan._asNullableString(json['description']) ??
          TraineePlan._asNullableString(json['details']),
      imageUrl: TraineePlan._asNullableString(
        json['image_url'] ?? json['image'],
      ),
      slug: TraineePlan._asNullableString(json['slug'] ?? json['workout_slug']),
    );
  }
}

class TraineePlanPivot {
  final String? tapChargeId;
  final DateTime? purchasedAt;
  final Object? items;

  const TraineePlanPivot({this.tapChargeId, this.purchasedAt, this.items});

  factory TraineePlanPivot.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return TraineePlanPivot(
      tapChargeId: TraineePlan._asNullableString(json['tap_charge_id']),
      purchasedAt: _parseDate(json['purchased_at']),
      items: _normalizeItems(rawItems),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final parsed = DateTime.tryParse(value.toString());
    return parsed;
  }

  static Object? _normalizeItems(dynamic value) {
    if (value == null) return null;
    if (value is Map<String, dynamic> || value is List) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic> || decoded is List) {
          return decoded;
        }
        return decoded;
      } catch (_) {
        return value;
      }
    }
    return value;
  }

  Map<String, dynamic>? get itemsAsMap =>
      items is Map<String, dynamic> ? items as Map<String, dynamic> : null;

  List<dynamic>? get itemsAsList => items is List ? items as List : null;
}
