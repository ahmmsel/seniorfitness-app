class TraineePlanRequestsBundle {
  final List<TraineePlanRequest> pending;
  final List<TraineePlanRequest> completed;

  const TraineePlanRequestsBundle({
    this.pending = const [],
    this.completed = const [],
  });

  List<TraineePlanRequest> get all {
    final combined = [...pending, ...completed];
    combined.sort((a, b) {
      final aDate = a.purchasedAt ?? a.createdAt;
      final bDate = b.purchasedAt ?? b.createdAt;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return combined;
  }
}

class TraineePlanRequest {
  final int id;
  final int traineeId;
  final int coachProfileId;
  final int? planId;
  final String status;
  final String planType;
  final Map<String, dynamic>? items;
  final DateTime? purchasedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final TraineeSnapshot trainee;
  final CoachPlanSnapshot? plan;

  const TraineePlanRequest({
    required this.id,
    required this.traineeId,
    required this.coachProfileId,
    this.planId,
    required this.status,
    required this.planType,
    this.items,
    this.purchasedAt,
    this.createdAt,
    this.updatedAt,
    required this.trainee,
    this.plan,
  });

  factory TraineePlanRequest.fromJson(Map<String, dynamic> json) {
    return TraineePlanRequest(
      id: _toInt(json['id']),
      traineeId: _toInt(json['trainee_id']),
      coachProfileId: _toInt(json['coach_profile_id']),
      planId: json['plan_id'] != null ? _toInt(json['plan_id']) : null,
      status: json['status']?.toString() ?? 'pending',
      planType: json['plan_type']?.toString() ?? 'full_package',
      items: (json['items'] as Map<String, dynamic>?),
      purchasedAt: _parseDate(json['purchased_at']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      trainee: TraineeSnapshot.fromJson(
        (json['trainee'] as Map<String, dynamic>? ?? const {}),
      ),
      plan: json['plan'] != null
          ? CoachPlanSnapshot.fromJson(
              Map<String, dynamic>.from(json['plan'] as Map),
            )
          : null,
    );
  }

  bool get isPending => status == 'pending';
  bool get hasPlan => planId != null || plan != null;
  String get traineeName => trainee.name;
  String get traineeEmail => trainee.email;
  String? get traineeAvatar => trainee.profileImageUrl;
  String get planTypeLabel => _translatePlanType(planType);
  String get statusLabel => isPending ? 'بانتظار إنشاء الخطة' : 'تم التسليم';
  String? get notes => items?['notes']?.toString();
  String? get goal => items?['goal']?.toString();

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static String _translatePlanType(String type) {
    switch (type) {
      case 'nutrition':
        return 'تغذية';
      case 'workout':
        return 'تمارين';
      case 'full_package':
        return 'باقة كاملة';
      default:
        return type;
    }
  }
}

class TraineeSnapshot {
  final int id;
  final String name;
  final String email;
  final String? profileImageUrl;

  const TraineeSnapshot({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageUrl,
  });

  factory TraineeSnapshot.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>?) ?? const {};
    final profileImage = json['profile_image_url'] ?? user['profile_image'];

    return TraineeSnapshot(
      id: TraineePlanRequest._toInt(json['id']),
      name: user['name']?.toString() ?? 'متدرب',
      email: user['email']?.toString() ?? '-',
      profileImageUrl:
          profileImage != null && profileImage.toString().isNotEmpty
          ? profileImage.toString()
          : null,
    );
  }
}

class CoachPlanSnapshot {
  final int id;
  final String title;
  final String? description;
  final String? type;

  const CoachPlanSnapshot({
    required this.id,
    required this.title,
    this.description,
    this.type,
  });

  factory CoachPlanSnapshot.fromJson(Map<String, dynamic> json) {
    return CoachPlanSnapshot(
      id: TraineePlanRequest._toInt(json['id']),
      title: json['title']?.toString() ?? 'خطة',
      description: json['description']?.toString(),
      type: json['type']?.toString(),
    );
  }
}
