import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SocialAuthResult {
  final String? accessToken;
  final String? idToken;
  final String? authorizationCode;
  final String? identityToken;
  final String? email;
  final Map<String, String>? fullName;
  final String provider;

  const SocialAuthResult({
    this.accessToken,
    this.idToken,
    this.authorizationCode,
    this.identityToken,
    this.email,
    this.fullName,
    required this.provider,
  });
}

class SocialAuthService {
  static final SocialAuthService _instance = SocialAuthService._internal();
  factory SocialAuthService() => _instance;
  SocialAuthService._internal();

  // Using web-based OAuth flow - backend handles token exchange with web client ID/secret
  late final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  /// Sign in with Google
  Future<SocialAuthResult> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        throw Exception('تم إلغاء تسجيل الدخول');
      }

      final GoogleSignInAuthentication auth = await account.authentication;

      // idToken is available for web-based flow
      // accessToken might be null without serverClientId
      return SocialAuthResult(
        provider: 'google',
        accessToken: auth.accessToken,
        idToken: auth.idToken,
        authorizationCode: account.serverAuthCode,
        email: account.email,
      );
    } catch (e) {
      throw Exception('فشل تسجيل الدخول عبر Google: ${e.toString()}');
    }
  }

  /// Sign in with Apple (iOS/macOS only, or web with proper config)
  Future<SocialAuthResult> signInWithApple() async {
    try {
      // Check platform support
      if (!kIsWeb && !Platform.isIOS && !Platform.isMacOS) {
        throw Exception('تسجيل الدخول عبر Apple غير مدعوم على هذا الجهاز');
      }

      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      Map<String, String>? fullName;
      if (credential.givenName != null || credential.familyName != null) {
        fullName = {
          if (credential.givenName != null) 'given_name': credential.givenName!,
          if (credential.familyName != null)
            'family_name': credential.familyName!,
        };
      }

      return SocialAuthResult(
        provider: 'apple',
        authorizationCode: credential.authorizationCode,
        identityToken: credential.identityToken,
        email: credential.email,
        fullName: fullName,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw Exception('تم إلغاء تسجيل الدخول');
      }
      throw Exception('فشل تسجيل الدخول عبر Apple: ${e.message}');
    } catch (e) {
      throw Exception('فشل تسجيل الدخول عبر Apple: ${e.toString()}');
    }
  }

  /// Generate a cryptographically secure nonce
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  /// Create SHA256 hash of input string
  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Sign out from all providers
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      // Apple doesn't have a programmatic sign out
    } catch (e) {
      // Ignore sign out errors
    }
  }
}
