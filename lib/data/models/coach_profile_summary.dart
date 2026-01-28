class CoachProfileSummary {
  final int? userId;
  final String? name;
  final String? email;
  final String? profileImage;
  final String? description;
  final String? specialty;
  final double? yearsOfExperience;
  final double? nutritionPrice;
  final double? workoutPrice;
  final double? fullPackagePrice;

  const CoachProfileSummary({
    this.userId,
    this.name,
    this.email,
    this.profileImage,
    this.description,
    this.specialty,
    this.yearsOfExperience,
    this.nutritionPrice,
    this.workoutPrice,
    this.fullPackagePrice,
  });

  factory CoachProfileSummary.fromJson(Map<String, dynamic> json) {
    final user =
        (json['user'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final coachProfile =
        (json['coach_profile'] as Map<String, dynamic>?) ??
        (json['profile'] as Map<String, dynamic>?) ??
        const <String, dynamic>{};

    String? parseImage(Map<String, dynamic> source) {
      final value = source['profile_image'] ?? source['profile_image_url'];
      return value is String && value.isNotEmpty ? value : null;
    }

    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return CoachProfileSummary(
      userId: user['id'] is int
          ? user['id'] as int
          : int.tryParse('${user['id']}'),
      name: user['name'] as String?,
      email: user['email'] as String?,
      profileImage: parseImage(coachProfile) ?? parseImage(user),
      description: coachProfile['description'] as String?,
      specialty: coachProfile['specialty'] as String?,
      yearsOfExperience: parseDouble(coachProfile['years_of_experience']),
      nutritionPrice: parseDouble(coachProfile['nutrition_price']),
      workoutPrice: parseDouble(coachProfile['workout_price']),
      fullPackagePrice: parseDouble(coachProfile['full_package_price']),
    );
  }

  factory CoachProfileSummary.empty() => const CoachProfileSummary();

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name! : 'مدرب';

  String get translatedSpecialty {
    switch (specialty) {
      case 'nutrition':
        return 'خطط التغذية';
      case 'workout':
        return 'خطط التمرين';
      case 'both':
        return 'برامج شاملة';
      default:
        return 'غير محدد';
    }
  }
}
