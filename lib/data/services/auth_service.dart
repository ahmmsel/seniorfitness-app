import 'dart:convert';

import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/core/services/social_auth_service.dart';
import 'package:app/core/storage/secure_storage.dart';
import 'package:app/data/models/social_auth_response.dart';
import 'package:app/data/models/user.dart';

class AuthService {
  final ApiClient apiClient = ApiClient();
  final SecureStorage secureStorage = SecureStorage();

  Future<bool> hasAuthToken() async {
    try {
      final token = await secureStorage.getAuthToken();

      return token != null && token.isNotEmpty;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> hasProfile() async {
    try {
      final response = await apiClient.get(Endpoint.checkProfile);
      final data = response.data;

      final hasTraineeProfile = data['has_trainee_profile'];
      final hasCoachProfile = data['has_coach_profile'];

      return hasTraineeProfile || hasCoachProfile;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, bool>> profile() async {
    try {
      final response = await apiClient.get(Endpoint.checkProfile);

      final data = response.data;
      final hasTraineeProfile = data['has_trainee_profile'];
      final hasCoachProfile = data['has_coach_profile'];

      return {
        'hasTraineeProfile': hasTraineeProfile,
        'hasCoachProfile': hasCoachProfile,
      };
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login({required String email, required String password}) async {
    try {
      final data = {'email': email, 'password': password};

      final response = await apiClient.post(Endpoint.login, data: data);

      final responseData = response.data;
      final user = User.fromJson(responseData);

      await SecureStorage().saveAuthToken(user.token);
    } catch (e) {
      rethrow;
    }
  }

  /// Sign in with Google - handles token exchange with backend
  /// Backend expects 'access_token' field per API documentation
  Future<SocialAuthResponse> signInWithGoogle({
    required String deviceName,
    String? locale,
  }) async {
    try {
      // Get Google credentials
      final socialAuthService = SocialAuthService();
      final socialResult = await socialAuthService.signInWithGoogle();

      // Use idToken if accessToken is not available (web-based flow)
      final token = socialResult.accessToken ?? socialResult.idToken;

      if (token == null || token.isEmpty) {
        throw Exception('لم نتمكن من الحصول على token من Google');
      }

      final payload = <String, dynamic>{
        'access_token': token,
        'device_name': deviceName,
        if (locale != null && locale.isNotEmpty) 'locale': locale,
      };

      final response = await apiClient.post(
        Endpoint.googleSignIn,
        data: payload,
      );
      return await _processSocialAuthResponse(response.data);
    } catch (e) {
      throw Exception('فشل تسجيل الدخول عبر Google: ${e.toString()}');
    }
  }

  /// Sign in with Apple - handles token exchange with backend
  /// Backend expects 'id_token' field per API documentation
  Future<SocialAuthResponse> signInWithApple({
    required String deviceName,
    String? locale,
  }) async {
    try {
      // Get Apple credentials
      final socialAuthService = SocialAuthService();
      final socialResult = await socialAuthService.signInWithApple();

      // Backend expects id_token (identityToken) per documented spec
      if (socialResult.identityToken == null ||
          socialResult.identityToken!.isEmpty) {
        throw Exception('لم نتمكن من الحصول على id_token من Apple');
      }

      final payload = <String, dynamic>{
        'id_token': socialResult.identityToken,
        'device_name': deviceName,
        if (locale != null && locale.isNotEmpty) 'locale': locale,
      };

      // Add user info if available (for first-time sign-in)
      if (socialResult.email != null && socialResult.email!.isNotEmpty) {
        payload['email'] = socialResult.email;
      }
      if (socialResult.fullName != null && socialResult.fullName!.isNotEmpty) {
        payload['full_name'] = socialResult.fullName;
      }

      final response = await apiClient.post(
        Endpoint.appleSignIn,
        data: payload,
      );
      return await _processSocialAuthResponse(response.data);
    } catch (e) {
      throw Exception('فشل تسجيل الدخول عبر Apple: ${e.toString()}');
    }
  }

  /// Complete Google OAuth using token from web redirect flow
  /// This is called after the WebView redirects back with a Sanctum token
  Future<void> completeGoogleOAuth({required String token}) async {
    try {
      // Save the token received from the backend redirect
      await secureStorage.saveAuthToken(token);
    } catch (e) {
      throw Exception('فشل حفظ رمز المصادقة: ${e.toString()}');
    }
  }

  /// Get the Google OAuth redirect URL
  /// Returns the backend URL that initiates Google OAuth
  String getGoogleOAuthUrl() {
    // Backend URL for Google OAuth redirect
    // This should match your backend's route for initiating Google OAuth
    // Remove /api/ suffix and add /auth/google/redirect
    const baseUrl = 'https://seniorfitnes.com';
    return '$baseUrl/auth/google/redirect';
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final data = {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };

      final response = await apiClient.post(Endpoint.register, data: data);

      final responseData = response.data;
      final user = User.fromJson(responseData);

      await secureStorage.saveAuthToken(user.token);
    } catch (e) {
      rethrow;
    }
  }

  /// Request password reset - sends reset link to email
  Future<String> forgotPassword({required String email}) async {
    try {
      final response = await apiClient.post(
        Endpoint.forgotPassword,
        data: {'email': email},
      );

      final data = response.data;
      return data['message'] as String? ??
          'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.';
    } catch (e) {
      rethrow;
    }
  }

  /// Reset password using token from email
  Future<String> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await apiClient.post(
        Endpoint.resetPassword,
        data: {
          'token': token,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      final data = response.data;
      return data['message'] as String? ??
          'تم إعادة تعيين كلمة المرور بنجاح. يرجى تسجيل الدخول بكلمة المرور الجديدة.';
    } catch (e) {
      rethrow;
    }
  }

  /// Remove stored auth token and all user data (hard reset on logout).
  Future<void> logout() async {
    try {
      // Delete auth token from secure storage
      await secureStorage.deleteAuthToken();

      // Clear all data from secure storage
      await secureStorage.deleteAll();
    } catch (e) {
      rethrow;
    }
  }

  /// Process social auth response and save user data
  Future<SocialAuthResponse> _processSocialAuthResponse(
    dynamic responseData,
  ) async {
    if (responseData is! Map<String, dynamic>) {
      throw Exception('استجابة غير متوقعة من الخادم أثناء تسجيل الدخول.');
    }

    final user = User.fromJson(responseData);

    if (user.token.isEmpty) {
      throw Exception('لم يزود الخادم برمز مصادقة صالح.');
    }

    // Save user token and data
    await secureStorage.saveAuthToken(user.token);
    await secureStorage.saveUserData(jsonEncode(user.toJson()));

    return SocialAuthResponse(
      user: user,
      tokenType: 'sanctum',
      isNewUser: false,
    );
  }
}
