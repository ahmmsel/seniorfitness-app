class SocialAuthConfig {
  const SocialAuthConfig._();

  /// Google OAuth server client ID used to mint ID tokens.
  /// Supply via `--dart-define=GOOGLE_SERVER_CLIENT_ID=xxx`.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  /// Apple Service ID (or bundle ID on iOS/macOS) registered with Apple.
  /// Supply via `--dart-define=APPLE_SERVICE_ID=com.example.service`.
  static const String appleServiceId = String.fromEnvironment(
    'APPLE_SERVICE_ID',
    defaultValue: '',
  );

  /// Redirect URI configured in the Apple developer portal for web/Android flows.
  /// Supply via `--dart-define=APPLE_REDIRECT_URI=https://example.com/callback`.
  static const String appleRedirectUri = String.fromEnvironment(
    'APPLE_REDIRECT_URI',
    defaultValue: '',
  );
}
