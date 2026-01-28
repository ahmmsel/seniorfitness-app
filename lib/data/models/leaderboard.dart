class Leaderboard {
  final int traineeId;
  final String name;
  final int completedDays;
  final bool badgeEarned;

  Leaderboard({
    required this.traineeId,
    required this.name,
    required this.completedDays,
    required this.badgeEarned,
  });

  factory Leaderboard.fromJson(Map<String, dynamic> json) {
    return Leaderboard(
      traineeId: _asInt(json['trainee_id']),
      name: (json['name'] ?? '') as String,
      completedDays: _asInt(json['completed_days']),
      badgeEarned: _asBool(json['badge_earned']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trainee_id': traineeId,
      'name': name,
      'completed_days': completedDays,
      'badge_earned': badgeEarned,
    };
  }

  static List<Leaderboard> fromJsonList(List<dynamic>? jsonList) {
    if (jsonList == null) return const [];
    return jsonList
        .whereType<Map<String, dynamic>>()
        .map(Leaderboard.fromJson)
        .toList();
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1';
    }
    return false;
  }
}
