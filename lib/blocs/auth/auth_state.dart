import 'package:equatable/equatable.dart';

enum AuthStatus {
  uninitialized,
  unauthenticated,
  awaitingProfile,
  authenticated,
  traineeProfile,
  coachProfile,
}

abstract class AuthState extends Equatable {
  final AuthStatus status;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    required this.status,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, isLoading, errorMessage];
}

class AuthInitial extends AuthState {
  const AuthInitial()
    : super(status: AuthStatus.uninitialized, isLoading: true);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({super.errorMessage})
    : super(status: AuthStatus.unauthenticated);
}

class AuthAwaitingProfile extends AuthState {
  const AuthAwaitingProfile() : super(status: AuthStatus.awaitingProfile);
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated() : super(status: AuthStatus.authenticated);
}

class AuthTraineeProfile extends AuthState {
  const AuthTraineeProfile() : super(status: AuthStatus.traineeProfile);
}

class AuthCoachProfile extends AuthState {
  const AuthCoachProfile() : super(status: AuthStatus.coachProfile);
}

class AuthLoading extends AuthState {
  final AuthStatus currentStatus;

  const AuthLoading({required this.currentStatus})
    : super(status: currentStatus, isLoading: true);

  @override
  List<Object?> get props => [status, isLoading, errorMessage, currentStatus];
}
