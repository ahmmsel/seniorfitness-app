class CoachProfile {
  String? description;
  String? specialty;
  double? yearsOfExperience;
  double? nutritionPrice;
  double? workoutPrice;
  double? fullPackagePrice;
  String? profileImagePath;

  CoachProfile({
    this.description,
    this.specialty,
    this.yearsOfExperience,
    this.nutritionPrice,
    this.workoutPrice,
    this.fullPackagePrice,
    this.profileImagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      // Backend allows nullable description, so don't include if null
      if (description != null && description!.isNotEmpty)
        'description': description,
      'specialty': specialty,
      'years_of_experience': yearsOfExperience,
      'nutrition_price': nutritionPrice,
      'workout_price': workoutPrice,
      'full_package_price': fullPackagePrice,
    };
  }
}
