class CoachDetail {
  const CoachDetail({
    required this.id,
    required this.name,
    required this.email,
    this.specialty,
    this.yearsOfExperience,
    this.nutritionPrice,
    this.workoutPrice,
    this.fullPackagePrice,
    this.profileImageUrl,
    this.certificates = const [],
    this.transformations = const [],
  });

  final int id;
  final String name;
  final String email;
  final String? specialty;
  final double? yearsOfExperience;
  final double? nutritionPrice;
  final double? workoutPrice;
  final double? fullPackagePrice;
  final String? profileImageUrl;
  final List<CoachCertificateDetail> certificates;
  final List<CoachTransformationDetail> transformations;

  factory CoachDetail.fromJson(Map<String, dynamic> json) {
    return CoachDetail(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      specialty: json['specialty']?.toString(),
      yearsOfExperience: json['years_of_experience'] != null
          ? double.tryParse('${json['years_of_experience']}')
          : null,
      nutritionPrice: json['nutrition_price'] != null
          ? double.tryParse('${json['nutrition_price']}')
          : null,
      workoutPrice: json['workout_price'] != null
          ? double.tryParse('${json['workout_price']}')
          : null,
      fullPackagePrice: json['full_package_price'] != null
          ? double.tryParse('${json['full_package_price']}')
          : null,
      profileImageUrl: json['profile_image_url']?.toString(),
      certificates:
          (json['certificates'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(CoachCertificateDetail.fromJson)
              .toList(growable: false) ??
          const [],
      transformations:
          (json['transformations'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(CoachTransformationDetail.fromJson)
              .toList(growable: false) ??
          const [],
    );
  }
}

class CoachCertificateDetail {
  const CoachCertificateDetail({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String? description;
  final String? imageUrl;

  factory CoachCertificateDetail.fromJson(Map<String, dynamic> json) {
    return CoachCertificateDetail(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      description: json['description']?.toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }
}

class CoachTransformationDetail {
  const CoachTransformationDetail({
    required this.id,
    required this.title,
    this.description,
    this.imageUrl,
  });

  final int id;
  final String title;
  final String? description;
  final String? imageUrl;

  factory CoachTransformationDetail.fromJson(Map<String, dynamic> json) {
    return CoachTransformationDetail(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }
}
