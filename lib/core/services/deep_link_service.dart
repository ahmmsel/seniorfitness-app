import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';

/// Result of parsing an OAuth callback deep link
class OAuthCallbackResult {
  final String? token;
  final String? error;
  final String? message;

  const OAuthCallbackResult({this.token, this.error, this.message});

  bool get isSuccess => token != null && token!.isNotEmpty;
  bool get isError => error != null;
}

/// Service for handling deep links in the app
class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  /// Stream controller for OAuth callbacks
  final _oauthCallbackController =
      StreamController<OAuthCallbackResult>.broadcast();

  /// Stream of OAuth callback results
  Stream<OAuthCallbackResult> get oauthCallbackStream =>
      _oauthCallbackController.stream;

  /// Initialize deep link listener
  Future<void> initialize() async {
    // Handle initial link (app opened via deep link - cold start)
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleIncomingLink(initialUri);
      }
    } catch (e) {
      debugPrint('DeepLinkService: Error getting initial link: $e');
    }

    // Handle subsequent links (app in background - warm start)
    try {
      _linkSubscription = _appLinks.uriLinkStream.listen(
        _handleIncomingLink,
        onError: (error) {
          debugPrint('DeepLinkService: Error in link stream: $error');
        },
      );
    } catch (e) {
      debugPrint('DeepLinkService: Error setting up link stream: $e');
    }
  }

  /// Handle incoming deep link
  void _handleIncomingLink(Uri uri) {
    debugPrint('DeepLinkService: Received deep link: $uri');

    // Check if this is an OAuth callback
    if (_isOAuthCallback(uri)) {
      final result = _parseOAuthCallback(uri);
      _oauthCallbackController.add(result);
    }
  }

  /// Check if the URI is an OAuth callback
  bool _isOAuthCallback(Uri uri) {
    // suniorfit://auth/callback?token=...
    return uri.scheme == 'suniorfit' &&
        uri.host == 'auth' &&
        uri.path == '/callback';
  }

  /// Parse OAuth callback URI to extract token or error
  OAuthCallbackResult _parseOAuthCallback(Uri uri) {
    final queryParams = uri.queryParameters;

    // Check for error first
    if (queryParams.containsKey('error')) {
      return OAuthCallbackResult(
        error: queryParams['error'],
        message: queryParams['message'] ?? 'فشل تسجيل الدخول',
      );
    }

    // Extract token
    final token = queryParams['token'];
    if (token == null || token.isEmpty) {
      return const OAuthCallbackResult(
        error: 'missing_token',
        message: 'لم يتم استلام رمز المصادقة',
      );
    }

    return OAuthCallbackResult(token: token);
  }

  /// Manually trigger OAuth callback (for testing or WebView interception)
  void triggerOAuthCallback(Uri uri) {
    if (_isOAuthCallback(uri)) {
      final result = _parseOAuthCallback(uri);
      _oauthCallbackController.add(result);
    }
  }

  /// Dispose of resources
  void dispose() {
    _linkSubscription?.cancel();
    _oauthCallbackController.close();
  }
}
