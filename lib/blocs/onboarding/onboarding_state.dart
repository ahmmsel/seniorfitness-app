import 'package:equatable/equatable.dart';
import 'package:app/data/models/trainee.dart';
import 'package:app/data/models/coach_profile.dart';

class OnboardingState extends Equatable {
  final Trainee trainee;
  final CoachProfile coachProfile;
  final bool isLoading;
  final String? errorMessage;

  static const List<String> specialties = ['nutrition', 'workout', 'both'];

  const OnboardingState({
    required this.trainee,
    required this.coachProfile,
    this.isLoading = false,
    this.errorMessage,
  });

  factory OnboardingState.initial() {
    return OnboardingState(
      trainee: Trainee(),
      coachProfile: CoachProfile(),
      isLoading: false,
      errorMessage: null,
    );
  }

  bool get isCoachFormValid {
    return coachProfile.specialty != null &&
        coachProfile.yearsOfExperience != null &&
        coachProfile.yearsOfExperience! >= 0 &&
        coachProfile.nutritionPrice != null &&
        coachProfile.nutritionPrice! >= 0 &&
        coachProfile.workoutPrice != null &&
        coachProfile.workoutPrice! >= 0 &&
        coachProfile.fullPackagePrice != null &&
        coachProfile.fullPackagePrice! >= 0;
  }

  OnboardingState copyWith({
    Trainee? trainee,
    CoachProfile? coachProfile,
    bool? isLoading,
    String? errorMessage,
  }) {
    return OnboardingState(
      trainee: trainee ?? this.trainee,
      coachProfile: coachProfile ?? this.coachProfile,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [trainee, coachProfile, isLoading, errorMessage];
}
