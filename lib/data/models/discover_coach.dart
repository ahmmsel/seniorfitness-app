class DiscoverCoach {
  const DiscoverCoach({
    required this.id,
    required this.userId,
    required this.coachId,
    required this.name,
    required this.email,
    this.specialty,
    this.yearsOfExperience,
    this.nutritionPrice,
    this.workoutPrice,
    this.fullPackagePrice,
    this.profileImageUrl,
    this.hasPurchasedPlan = false,
  });

  final int id;
  final int userId;
  final int coachId;
  final String name;
  final String email;
  final String? specialty;
  final int? yearsOfExperience;
  final double? nutritionPrice;
  final double? workoutPrice;
  final double? fullPackagePrice;
  final String? profileImageUrl;
  final bool hasPurchasedPlan;

  factory DiscoverCoach.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return DiscoverCoach(
      id: json['id'] is int
          ? json['id'] as int
          : int.parse(json['id'].toString()),
      userId: json['user_id'] is int
          ? json['user_id'] as int
          : int.parse(json['user_id'].toString()),
      coachId: json['coach_id'] is int
          ? json['coach_id'] as int
          : int.parse(json['coach_id'].toString()),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      specialty: json['specialty']?.toString(),
      yearsOfExperience: json['years_of_experience'] == null
          ? null
          : int.tryParse(json['years_of_experience'].toString()),
      nutritionPrice: parseDouble(json['nutrition_price']),
      workoutPrice: parseDouble(json['workout_price']),
      fullPackagePrice: parseDouble(json['full_package_price']),
      profileImageUrl: json['profile_image_url']?.toString(),
      hasPurchasedPlan: json['has_purchase'] == true,
    );
  }
}

class DiscoverCoachesResponse {
  const DiscoverCoachesResponse({
    required this.currentPage,
    required this.coaches,
    required this.perPage,
    required this.total,
    required this.firstPageUrl,
    required this.lastPageUrl,
    required this.path,
    this.nextPageUrl,
    this.prevPageUrl,
    this.from,
    this.to,
  });

  final int currentPage;
  final List<DiscoverCoach> coaches;
  final int perPage;
  final int total;
  final String firstPageUrl;
  final String lastPageUrl;
  final String path;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final int? from;
  final int? to;

  bool get hasNextPage => nextPageUrl != null;
  bool get hasPreviousPage => prevPageUrl != null;

  factory DiscoverCoachesResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'] as List? ?? const [];
    return DiscoverCoachesResponse(
      currentPage: json['current_page'] is int
          ? json['current_page'] as int
          : int.tryParse(json['current_page'].toString()) ?? 1,
      coaches: rawList
          .whereType<Map<String, dynamic>>()
          .map(DiscoverCoach.fromJson)
          .toList(growable: false),
      perPage: json['per_page'] is int
          ? json['per_page'] as int
          : int.tryParse(json['per_page'].toString()) ?? 10,
      total: json['total'] is int
          ? json['total'] as int
          : int.tryParse(json['total'].toString()) ?? rawList.length,
      firstPageUrl: json['first_page_url']?.toString() ?? '',
      lastPageUrl: json['last_page_url']?.toString() ?? '',
      nextPageUrl: json['next_page_url']?.toString(),
      prevPageUrl: json['prev_page_url']?.toString(),
      path: json['path']?.toString() ?? '',
      from: json['from'] == null ? null : int.tryParse(json['from'].toString()),
      to: json['to'] == null ? null : int.tryParse(json['to'].toString()),
    );
  }
}
