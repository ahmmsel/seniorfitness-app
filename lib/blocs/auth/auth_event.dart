import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;

  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object?> get props => [name, email, password, passwordConfirmation];
}

class AuthGoogleSignInRequested extends AuthEvent {
  final String? locale;

  const AuthGoogleSignInRequested({this.locale});

  @override
  List<Object?> get props => [locale];
}

class AuthAppleSignInRequested extends AuthEvent {
  final String? locale;

  const AuthAppleSignInRequested({this.locale});

  @override
  List<Object?> get props => [locale];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthRefreshRequested extends AuthEvent {
  const AuthRefreshRequested();
}

/// Event when OAuth token is received from WebView redirect flow
class AuthOAuthTokenReceived extends AuthEvent {
  final String token;

  const AuthOAuthTokenReceived({required this.token});

  @override
  List<Object?> get props => [token];
}
