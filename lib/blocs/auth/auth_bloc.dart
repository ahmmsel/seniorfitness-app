import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/api/api_exception.dart';
import 'package:app/data/services/auth_service.dart';
import 'package:app/core/services/device_service.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/blocs/auth/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  final DeviceService _deviceService;

  AuthBloc({required AuthService authService})
    : _authService = authService,
      _deviceService = DeviceService(),
      super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthGoogleSignInRequested>(_onAuthGoogleSignInRequested);
    on<AuthAppleSignInRequested>(_onAuthAppleSignInRequested);
    on<AuthRefreshRequested>(_onAuthRefreshRequested);
    on<AuthOAuthTokenReceived>(_onAuthOAuthTokenReceived);
  }

  /// Get the Google OAuth URL for WebView
  String get googleOAuthUrl => _authService.getGoogleOAuthUrl();

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));

    try {
      final hasToken = await _authService.hasAuthToken();
      final profile = await _authService.profile();

      if (!hasToken) {
        emit(const AuthUnauthenticated());
      } else if (!profile['hasTraineeProfile']! &&
          !profile['hasCoachProfile']!) {
        emit(const AuthAwaitingProfile());
      } else if (profile['hasTraineeProfile']!) {
        emit(const AuthTraineeProfile());
      } else if (profile['hasCoachProfile']!) {
        emit(const AuthCoachProfile());
      } else {
        emit(const AuthAuthenticated());
      }
    } catch (e) {
      final errorMessage = _extractErrorMessage(e);
      emit(AuthUnauthenticated(errorMessage: errorMessage));
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));

    try {
      await _authService.login(email: event.email, password: event.password);
      await _emitStateFromProfile(emit);
    } catch (e) {
      final errorMessage = _extractErrorMessage(e);
      emit(AuthUnauthenticated(errorMessage: errorMessage));
    }
  }

  Future<void> _onAuthRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));

    try {
      await _authService.register(
        name: event.name,
        email: event.email,
        password: event.password,
        passwordConfirmation: event.passwordConfirmation,
      );

      emit(const AuthAuthenticated());
    } catch (e) {
      final errorMessage = _extractErrorMessage(e);
      emit(AuthUnauthenticated(errorMessage: errorMessage));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));

    try {
      // Perform logout from auth service
      await _authService.logout();

      // Clear all shared preferences (except critical app settings if needed)
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Emit unauthenticated state
      emit(const AuthUnauthenticated());
    } catch (e) {
      final errorMessage = _extractErrorMessage(e);
      emit(AuthUnauthenticated(errorMessage: errorMessage));
    }
  }

  Future<void> _onAuthGoogleSignInRequested(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));
    try {
      final deviceName = await _deviceService.getDeviceName();
      await _authService.signInWithGoogle(
        deviceName: deviceName,
        locale: event.locale,
      );
      await _emitStateFromProfile(emit);
    } catch (e) {
      final errorMessage = _extractErrorMessage(e);
      emit(AuthUnauthenticated(errorMessage: errorMessage));
    }
  }

  Future<void> _onAuthAppleSignInRequested(
    AuthAppleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));
    try {
      final deviceName = await _deviceService.getDeviceName();
      await _authService.signInWithApple(
        deviceName: deviceName,
        locale: event.locale,
      );
      await _emitStateFromProfile(emit);
    } catch (e) {
      final errorMessage = _extractErrorMessage(e);
      emit(AuthUnauthenticated(errorMessage: errorMessage));
    }
  }

  Future<void> _onAuthRefreshRequested(
    AuthRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));

    try {
      final hasToken = await _authService.hasAuthToken();
      final profile = await _authService.profile();

      if (!hasToken) {
        emit(const AuthUnauthenticated());
      } else if (!profile['hasTraineeProfile']! &&
          !profile['hasCoachProfile']!) {
        emit(const AuthAwaitingProfile());
      } else if (profile['hasTraineeProfile']!) {
        emit(const AuthTraineeProfile());
      } else if (profile['hasCoachProfile']!) {
        emit(const AuthCoachProfile());
      } else {
        emit(const AuthAuthenticated());
      }
    } catch (e) {
      // Keep current state on error
      emit(state);
    }
  }

  /// Handle OAuth token received from WebView redirect
  Future<void> _onAuthOAuthTokenReceived(
    AuthOAuthTokenReceived event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(currentStatus: state.status));

    try {
      // Save the token from the WebView redirect
      await _authService.completeGoogleOAuth(token: event.token);

      // Emit state based on user profile
      await _emitStateFromProfile(emit);
    } catch (e) {
      final errorMessage = _extractErrorMessage(e);
      emit(AuthUnauthenticated(errorMessage: errorMessage));
    }
  }

  Future<void> _emitStateFromProfile(Emitter<AuthState> emit) async {
    final profile = await _authService.profile();

    if (profile['hasCoachProfile'] == true) {
      emit(const AuthCoachProfile());
    } else if (profile['hasTraineeProfile'] == true) {
      emit(const AuthTraineeProfile());
    } else {
      emit(const AuthAwaitingProfile());
    }
  }

  /// Extract user-friendly error message from exception
  String _extractErrorMessage(dynamic error) {
    if (error is ApiException) {
      // For validation errors, return all validation messages
      if (error.isValidationError) {
        return error.validationMessage;
      }
      // For other errors, return the message
      return error.message;
    }
    // Fallback for unexpected errors
    return error.toString();
  }
}
