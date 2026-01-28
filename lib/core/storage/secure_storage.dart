import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static final SecureStorage _instance = SecureStorage._();
  factory SecureStorage() => _instance;
  SecureStorage._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _authTokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';

  Future<void> saveAuthToken(String token) async {
    await _storage.write(key: _authTokenKey, value: token);
  }

  Future<String?> getAuthToken() async {
    return _storage.read(key: _authTokenKey);
  }

  Future<void> deleteAuthToken() async {
    await _storage.delete(key: _authTokenKey);
  }

  Future<void> saveUserData(String userData) async {
    await _storage.write(key: _userDataKey, value: userData);
  }

  Future<String?> getUserData() async {
    return _storage.read(key: _userDataKey);
  }

  Future<void> deleteUserData() async {
    await _storage.delete(key: _userDataKey);
  }

  /// Get current user ID from stored user data
  /// Returns null if user data is not available or parsing fails
  Future<int?> getCurrentUserId() async {
    try {
      final userDataStr = await getUserData();
      if (userDataStr == null || userDataStr.isEmpty) {
        return null;
      }

      final userData = jsonDecode(userDataStr) as Map<String, dynamic>;
      final id = userData['id'];

      // Handle both String and int types
      if (id is int) {
        return id;
      } else if (id is String) {
        return int.tryParse(id);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// Delete all stored data (for complete logout/reset)
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
