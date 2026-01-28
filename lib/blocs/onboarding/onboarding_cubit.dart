import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/blocs/onboarding/onboarding_state.dart';
import 'package:app/data/models/trainee.dart';
import 'package:app/data/models/coach_profile.dart';
import 'package:app/data/services/trainee_service.dart';
import 'package:app/data/services/coach_service.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final TraineeService _traineeService;
  final CoachService _coachService;

  OnboardingCubit({
    required TraineeService traineeService,
    required CoachService coachService,
  }) : _traineeService = traineeService,
       _coachService = coachService,
       super(OnboardingState.initial());

  // --- Trainee Logic ---
  void setGoal(String goal) {
    final updatedTrainee = Trainee(
      goal: goal,
      height: state.trainee.height,
      weight: state.trainee.weight,
      level: state.trainee.level,
      bodyType: state.trainee.bodyType,
    );
    emit(state.copyWith(trainee: updatedTrainee));
  }

  void setPersonalInfo({
    required double height,
    required double weight,
    required String level,
  }) {
    final updatedTrainee = Trainee(
      goal: state.trainee.goal,
      height: height,
      weight: weight,
      level: level,
      bodyType: state.trainee.bodyType,
    );
    emit(state.copyWith(trainee: updatedTrainee));
  }

  void setBodyType(String bodyType) {
    final updatedTrainee = Trainee(
      goal: state.trainee.goal,
      height: state.trainee.height,
      weight: state.trainee.weight,
      level: state.trainee.level,
      bodyType: bodyType,
    );
    emit(state.copyWith(trainee: updatedTrainee));
  }

  Future<void> createTraineeProfile() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      await _traineeService.createTraineeProfile(state.trainee);
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      rethrow;
    }
  }

  // --- Coach Logic ---
  void updateCoachProfile({
    String? description,
    String? specialty,
    double? yearsOfExperience,
    double? nutritionPrice,
    double? workoutPrice,
    double? fullPackagePrice,
    String? profileImagePath,
  }) {
    final updatedCoachProfile = CoachProfile(
      description: description ?? state.coachProfile.description,
      specialty: specialty ?? state.coachProfile.specialty,
      yearsOfExperience:
          yearsOfExperience ?? state.coachProfile.yearsOfExperience,
      nutritionPrice: nutritionPrice ?? state.coachProfile.nutritionPrice,
      workoutPrice: workoutPrice ?? state.coachProfile.workoutPrice,
      fullPackagePrice: fullPackagePrice ?? state.coachProfile.fullPackagePrice,
      profileImagePath: profileImagePath ?? state.coachProfile.profileImagePath,
    );
    emit(state.copyWith(coachProfile: updatedCoachProfile));
  }

  Future<void> createCoachProfile() async {
    if (!state.isCoachFormValid) {
      throw Exception('Please fill all required coach fields correctly.');
    }

    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      await _coachService.createCoachProfile(
        state.coachProfile.toJson(),
        profileImagePath: state.coachProfile.profileImagePath,
      );
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      rethrow;
    }
  }
}
