class Challenge {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String? badge;
  final int durationDays;
  final DateTime startDate;
  final String status;
  final RemainingTime remaining;
  final bool? joined;
  final List<int> completedDays;

  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.badge,
    required this.durationDays,
    required this.status,
    required this.remaining,
    required this.startDate,
    this.joined,
    List<int>? completedDays,
  }) : completedDays = completedDays ?? const [];

  bool get hasEnded {
    return status.toLowerCase() == 'ended' ||
        status.toLowerCase() == 'completed' ||
        status.toLowerCase() == 'finished' ||
        (remaining.days <= 0 && remaining.hours <= 0 && remaining.minutes <= 0);
  }

  factory Challenge.fromJson(
    Map<String, dynamic> json, {
    bool isDetail = false,
  }) {
    final Map<String, dynamic> challengeData;
    bool? joined;
    List<int>? completedDays;

    if (isDetail) {
      challengeData = (json['challenge'] as Map<String, dynamic>?) ?? const {};
      joined = json['joined'] as bool?;
      completedDays = _parseCompletedDays(json['completed_days']);
    } else {
      challengeData = json;
    }

    return Challenge(
      id: _asString(challengeData['id']),
      title: _asString(challengeData['title']),
      description: _asString(challengeData['description']),
      imageUrl: _asString(challengeData['image_url']),
      badge: _asNullableString(challengeData['badge']),
      durationDays: _asInt(challengeData['duration_days']),
      status: _asString(challengeData['status']),
      remaining: RemainingTime.fromJson(challengeData['remaining']),
      startDate: _parseDate(challengeData['start_date']),
      joined: joined,
      completedDays: completedDays,
    );
  }

  static List<Challenge> fromJsonList(List<dynamic>? list) {
    if (list == null) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => Challenge.fromJson(e))
        .toList();
  }

  static List<int> _parseCompletedDays(dynamic value) {
    if (value is List) {
      return value
          .map((item) => item is int ? item : int.tryParse('$item'))
          .whereType<int>()
          .toList();
    }
    return const [];
  }

  static String _asString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  static String? _asNullableString(dynamic value) {
    if (value == null || (value is String && value.isEmpty)) {
      return null;
    }
    return value.toString();
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.fromMillisecondsSinceEpoch(0);
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}

class RemainingTime {
  final int days;
  final int hours;
  final int minutes;

  const RemainingTime({
    required this.days,
    required this.hours,
    required this.minutes,
  });

  factory RemainingTime.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return RemainingTime(
        days: _asInt(json['days']),
        hours: _asInt(json['hours']),
        minutes: _asInt(json['minutes']),
      );
    }
    return const RemainingTime(days: 0, hours: 0, minutes: 0);
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
