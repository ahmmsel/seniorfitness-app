import 'package:app/data/models/coach_plan.dart';

class CoachPurchase {
  final String id;
  final String status;
  final String planType;
  final String? traineeName;
  final int? traineeId;
  final double? amount;
  final String? currency;
  final String tapChargeId;
  final DateTime? purchasedAt;
  final List<CoachPurchaseItem> items;
  final Map<String, dynamic>? paymentRaw;
  final CoachPlan? plan;

  const CoachPurchase({
    required this.id,
    required this.status,
    required this.planType,
    required this.tapChargeId,
    this.traineeName,
    this.traineeId,
    this.amount,
    this.currency,
    this.purchasedAt,
    this.items = const [],
    this.paymentRaw,
    this.plan,
  });

  factory CoachPurchase.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['requested_items'] ?? [];
    return CoachPurchase(
      id: json['id'].toString(),
      status: json['status'] ?? 'pending',
      planType: json['plan_type'] ?? 'workout',
      traineeName: json['trainee_name'] ?? json['trainee']?['name'],
      traineeId: json['trainee_id'] ?? json['trainee']?['id'],
      amount: _toDouble(json['amount']),
      currency: json['currency'] ?? json['payment']?['currency'],
      tapChargeId: json['tap_charge_id'] ?? '',
      purchasedAt: _parseDate(json['purchased_at'] ?? json['created_at']),
      items: CoachPurchaseItem.listFromJson(rawItems),
      paymentRaw: json['payment'] as Map<String, dynamic>?,
      plan: json['plan'] != null
          ? CoachPlan.fromJson(json['plan'] as Map<String, dynamic>)
          : null,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}

class CoachPurchaseItem {
  final String type;
  final int? referenceId;
  final String? name;
  final Map<String, dynamic>? meta;

  const CoachPurchaseItem({
    required this.type,
    this.referenceId,
    this.name,
    this.meta,
  });

  factory CoachPurchaseItem.fromJson(Map<String, dynamic> json) {
    return CoachPurchaseItem(
      type: json['type'] ?? 'custom',
      referenceId: json['id'] != null
          ? int.tryParse(json['id'].toString())
          : null,
      name: json['name'] ?? json['title'],
      meta: json['meta'] as Map<String, dynamic>?,
    );
  }

  static List<CoachPurchaseItem> listFromJson(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map((item) => CoachPurchaseItem.fromJson(item))
          .toList();
    }
    return const [];
  }
}

class TraineePurchaseNotification {
  final String id;
  final String traineePlanId;
  final String planType;
  final String? traineeName;
  final List<CoachPurchaseItem> items;
  final String tapChargeId;
  final DateTime? createdAt;
  final bool isRead;

  const TraineePurchaseNotification({
    required this.id,
    required this.traineePlanId,
    required this.planType,
    required this.items,
    required this.tapChargeId,
    this.traineeName,
    this.createdAt,
    this.isRead = false,
  });

  factory TraineePurchaseNotification.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] ?? json;
    return TraineePurchaseNotification(
      id: json['id'].toString(),
      traineePlanId: payload['trainee_plan_id'].toString(),
      planType: payload['plan_type'] ?? 'workout',
      traineeName: payload['trainee_name'],
      items: CoachPurchaseItem.listFromJson(payload['items']),
      tapChargeId: payload['tap_charge_id'] ?? '',
      createdAt: CoachPurchase._parseDate(json['created_at']),
      isRead: json['read_at'] != null,
    );
  }
}
