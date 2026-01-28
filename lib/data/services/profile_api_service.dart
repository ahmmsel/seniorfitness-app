// Minimal, robust ProfileApiService implementation
import 'dart:convert';
import 'dart:io';

import 'package:app/core/api/endpoint.dart';
import 'package:app/core/storage/secure_storage.dart';
import 'package:http/http.dart' as http;

class ProfileUpdateException implements Exception {
  ProfileUpdateException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ProfileApiService {
  ProfileApiService({http.Client? client, SecureStorage? storage})
    : _client = client ?? http.Client(),
      _storage = storage ?? SecureStorage();

  final http.Client _client;
  final SecureStorage _storage;

  static Uri _buildUri(String path) {
    final base = Endpoint.baseUrl.endsWith('/')
        ? Endpoint.baseUrl.substring(0, Endpoint.baseUrl.length - 1)
        : Endpoint.baseUrl;
    return Uri.parse('$base/$path');
  }

  // Use explicit update endpoints (POST /api/trainee/profile/update)
  Uri get _traineeProfileUri => _buildUri('trainee/profile/update');
  Uri get _coachProfileUri => _buildUri('coach/profile/update');
  Uri get _coachImageUri => _buildUri('coach/profile/image');

  Future<String?> _token() => _storage.getAuthToken();

  Map<String, String> _headers(String token) => {
    HttpHeaders.authorizationHeader: 'Bearer $token',
    HttpHeaders.acceptHeader: 'application/json',
  };

  Future<void> updateTraineeProfile({
    double? height,
    double? weight,
    String? goal,
    String? level,
    String? bodyType,
    File? profileImage,
  }) async {
    final token = await _token();
    if (token == null || token.isEmpty) {
      throw ProfileUpdateException('يجب تسجيل الدخول.');
    }

    final fields = <String, String>{};
    if (height != null) fields['height'] = height.toString();
    if (weight != null) fields['weight'] = weight.toString();
    if (goal != null) fields['goal'] = goal;
    if (level != null) fields['level'] = level;
    if (bodyType != null) fields['body_type'] = bodyType;

    if (profileImage == null) {
      // Send JSON via POST to the update endpoint
      final resp = await _client.post(
        _traineeProfileUri,
        headers: {
          ..._headers(token),
          HttpHeaders.contentTypeHeader: 'application/json',
        },
        body: jsonEncode(fields),
      );

      if (resp.statusCode == 200) return;
      final bodyJson = resp.body.isEmpty
          ? {}
          : jsonDecode(resp.body) as Map<String, dynamic>;
      throw ProfileUpdateException(
        bodyJson['message']?.toString() ?? 'حدث خطأ أثناء التحديث.',
      );
    }

    // multipart upload via POST
    final request = http.MultipartRequest('POST', _traineeProfileUri)
      ..headers.addAll(_headers(token));
    fields.forEach((k, v) => request.fields[k] = v);
    request.files.add(
      await http.MultipartFile.fromPath('profile_image', profileImage.path),
    );

    final streamed = await request.send();
    final respBody = await streamed.stream.bytesToString();
    if (streamed.statusCode == 200) return;
    final bodyJson = respBody.isEmpty
        ? {}
        : jsonDecode(respBody) as Map<String, dynamic>;
    throw ProfileUpdateException(
      bodyJson['message']?.toString() ?? 'حدث خطأ أثناء رفع الصورة.',
    );
  }

  Future<void> updateTraineeProfileData({
    double? height,
    double? weight,
    String? goal,
    String? level,
    String? bodyType,
    File? profileImage,
  }) async {
    return updateTraineeProfile(
      height: height,
      weight: weight,
      goal: goal,
      level: level,
      bodyType: bodyType,
      profileImage: profileImage,
    );
  }

  void _validateImageFile(File file) {
    final extension = file.path.split('.').last.toLowerCase();
    const allowed = {'jpg', 'jpeg', 'png', 'webp'};
    if (!allowed.contains(extension)) {
      throw ProfileUpdateException('نوع الملف غير مدعوم.');
    }
  }

  Future<void> _validateImageSize(File file) async {
    // Backend validation expects max 4096 KB (4 MB)
    const maxBytes = 4 * 1024 * 1024;
    final len = await file.length();
    if (len > maxBytes) throw ProfileUpdateException('حجم الصورة كبير جداً.');
  }

  Future<void> updateCoachProfileData({
    String? description,
    String? specialty,
    double? yearsOfExperience,
    double? nutritionPrice,
    double? workoutPrice,
    double? fullPackagePrice,
    File? profileImage,
    bool? removeAvatar,
  }) async {
    final token = await _token();
    if (token == null || token.isEmpty) {
      throw ProfileUpdateException('يجب تسجيل الدخول.');
    }

    final payload = <String, dynamic>{};
    if (description != null) payload['description'] = description;
    if (specialty != null) payload['specialty'] = specialty;
    if (yearsOfExperience != null) {
      payload['years_of_experience'] = yearsOfExperience;
    }
    if (nutritionPrice != null) payload['nutrition_price'] = nutritionPrice;
    if (workoutPrice != null) payload['workout_price'] = workoutPrice;
    if (fullPackagePrice != null) {
      payload['full_package_price'] = fullPackagePrice;
    }
    if (removeAvatar == true) payload['remove_avatar'] = true;

    // If there's an image, do a multipart PATCH request
    if (profileImage != null) {
      _validateImageFile(profileImage);
      await _validateImageSize(profileImage);

      final request = http.MultipartRequest('POST', _coachProfileUri)
        ..headers.addAll(_headers(token));
      payload.forEach((k, v) => request.fields[k] = v.toString());
      // Use `profile_image` field name to match backend rules
      request.files.add(
        await http.MultipartFile.fromPath('profile_image', profileImage.path),
      );

      final streamed = await request.send();
      final respBody = await streamed.stream.bytesToString();
      if (streamed.statusCode == 200) return;
      final bodyJson = respBody.isEmpty
          ? {}
          : jsonDecode(respBody) as Map<String, dynamic>;
      throw ProfileUpdateException(
        bodyJson['message']?.toString() ?? 'حدث خطأ أثناء رفع الصورة.',
      );
    }

    // Otherwise send a JSON POST
    final resp = await _client.post(
      _coachProfileUri,
      headers: {
        ..._headers(token),
        HttpHeaders.contentTypeHeader: 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (resp.statusCode == 200) return;
    final bodyJson = resp.body.isEmpty
        ? {}
        : jsonDecode(resp.body) as Map<String, dynamic>;
    throw ProfileUpdateException(
      bodyJson['message']?.toString() ?? 'حدث خطأ أثناء التحديث.',
    );
  }

  Future<String> updateCoachProfileImage(File file) async {
    _validateImageFile(file);
    await _validateImageSize(file);

    final token = await _token();
    if (token == null || token.isEmpty) {
      throw ProfileUpdateException('يجب تسجيل الدخول.');
    }

    final request = http.MultipartRequest('POST', _coachImageUri)
      ..headers.addAll(_headers(token))
      ..files.add(
        await http.MultipartFile.fromPath('profile_image', file.path),
      );

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();
    final decoded = body.isEmpty
        ? {}
        : jsonDecode(body) as Map<String, dynamic>;
    if (streamed.statusCode == 200) {
      final data = decoded['profile'] as Map<String, dynamic>? ?? decoded;
      final url = data['profile_image_url'] ?? data['profile_image'];
      if (url is String) return url;
      return '';
    }

    throw ProfileUpdateException(
      decoded['message']?.toString() ?? 'حدث خطأ أثناء رفع الصورة.',
    );
  }
}
