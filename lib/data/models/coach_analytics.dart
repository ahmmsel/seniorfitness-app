class CoachAnalytics {
  final int totalPlans;
  final int uniqueTrainees;
  final double revenue;
  final List<RecentPurchase> recentPurchases;

  const CoachAnalytics({
    required this.totalPlans,
    required this.uniqueTrainees,
    required this.revenue,
    required this.recentPurchases,
  });

  factory CoachAnalytics.fromJson(Map<String, dynamic> json) {
    return CoachAnalytics(
      totalPlans: _parseInt(json['total_plans']),
      uniqueTrainees: _parseInt(json['unique_trainees']),
      revenue: _parseDouble(json['revenue']),
      recentPurchases: _parsePurchases(json['recent_purchases']),
    );
  }

  factory CoachAnalytics.empty() => const CoachAnalytics(
    totalPlans: 0,
    uniqueTrainees: 0,
    revenue: 0,
    recentPurchases: <RecentPurchase>[],
  );

  CoachAnalytics copyWith({
    int? totalPlans,
    int? uniqueTrainees,
    double? revenue,
    List<RecentPurchase>? recentPurchases,
  }) {
    return CoachAnalytics(
      totalPlans: totalPlans ?? this.totalPlans,
      uniqueTrainees: uniqueTrainees ?? this.uniqueTrainees,
      revenue: revenue ?? this.revenue,
      recentPurchases: recentPurchases ?? this.recentPurchases,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static List<RecentPurchase> _parsePurchases(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map<String, dynamic>>()
          .map(RecentPurchase.fromJson)
          .toList();
    }
    return const [];
  }
}

class RecentPurchase {
  final int id;
  final int traineeId;
  final String? traineeName;
  final int? planId;
  final String? planType;
  final DateTime? purchasedAt;

  const RecentPurchase({
    required this.id,
    required this.traineeId,
    this.traineeName,
    this.planId,
    this.planType,
    this.purchasedAt,
  });

  factory RecentPurchase.fromJson(Map<String, dynamic> json) {
    return RecentPurchase(
      id: CoachAnalytics._parseInt(json['id']),
      traineeId: CoachAnalytics._parseInt(json['trainee_id']),
      traineeName: json['trainee_name'] as String?,
      planId: _optionalInt(json['plan_id']),
      planType: json['plan_type'] as String?,
      purchasedAt: _parseDate(json['purchased_at']),
    );
  }

  static int? _optionalInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
