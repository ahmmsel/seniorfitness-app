import 'package:app/data/models/user.dart';

class SocialAuthResponse {
  final User user;
  final String tokenType;
  final int? expiresIn;
  final bool isNewUser;

  const SocialAuthResponse({
    required this.user,
    required this.tokenType,
    this.expiresIn,
    this.isNewUser = false,
  });

  factory SocialAuthResponse.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] ?? json) as Map<String, dynamic>;
    final userData =
        (data['user'] ?? const <String, dynamic>{}) as Map<String, dynamic>;
    final authData =
        (data['auth'] ?? const <String, dynamic>{}) as Map<String, dynamic>;

    final firstName = (userData['first_name'] ?? '').toString().trim();
    final lastName = (userData['last_name'] ?? '').toString().trim();
    final fallbackName = [
      firstName,
      lastName,
    ].where((part) => part.isNotEmpty).join(' ').trim();

    final user = User(
      id: userData['id'].toString(),
      name: (userData['name'] ?? fallbackName).toString().trim(),
      email: (userData['email'] ?? '').toString(),
      token: (authData['access_token'] ?? '').toString(),
    );

    return SocialAuthResponse(
      user: user,
      tokenType: (authData['token_type'] ?? 'sanctum').toString(),
      expiresIn: (authData['expires_in'] as num?)?.toInt(),
      isNewUser: (userData['is_new_user'] as bool?) ?? false,
    );
  }
}
