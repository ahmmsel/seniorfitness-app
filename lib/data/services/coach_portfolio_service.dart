import 'package:app/core/api/api_client.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/data/models/coach_portfolio.dart';
import 'package:dio/dio.dart';

class CoachPortfolioService {
  CoachPortfolioService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<CoachTransformation>> fetchTransformations() async {
    final response = await _apiClient.get(Endpoint.coachTransformations);
    final data = response.data;
    final list = data is Map<String, dynamic> ? data['transformations'] : data;
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(CoachTransformation.fromJson)
          .toList(growable: false);
    }
    return const [];
  }

  Future<CoachTransformation> createTransformation({
    required String title,
    String? description,
    String? imagePath,
    String? imageName,
  }) async {
    final response = await _apiClient.post(
      Endpoint.coachTransformations,
      data: await _buildPayload(
        fields: {'title': title, 'description': description},
        imagePath: imagePath,
        imageName: imageName,
      ),
      options: imagePath != null && imagePath.isNotEmpty
          ? Options(contentType: 'multipart/form-data')
          : Options(contentType: 'application/json'),
    );
    final map = _extractObject(response.data, 'transformation');
    return CoachTransformation.fromJson(map);
  }

  Future<void> deleteTransformation(int id) async {
    await _apiClient.delete(Endpoint.coachTransformationById('$id'));
  }

  Future<List<CoachCertificate>> fetchCertificates() async {
    final response = await _apiClient.get(Endpoint.coachCertificates);
    final data = response.data;
    final list = data is Map<String, dynamic> ? data['certificates'] : data;
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(CoachCertificate.fromJson)
          .toList(growable: false);
    }
    return const [];
  }

  Future<CoachCertificate> createCertificate({
    required String name,
    String? description,
    String? imagePath,
    String? imageName,
  }) async {
    final response = await _apiClient.post(
      Endpoint.coachCertificates,
      data: await _buildPayload(
        fields: {'name': name, 'description': description},
        imagePath: imagePath,
        imageName: imageName,
      ),
      options: imagePath != null && imagePath.isNotEmpty
          ? Options(contentType: 'multipart/form-data')
          : Options(contentType: 'application/json'),
    );
    final map = _extractObject(response.data, 'certificate');
    return CoachCertificate.fromJson(map);
  }

  Future<void> deleteCertificate(int id) async {
    await _apiClient.delete(Endpoint.coachCertificateById('$id'));
  }

  Future<dynamic> _buildPayload({
    required Map<String, String?> fields,
    String? imagePath,
    String? imageName,
  }) async {
    final cleaned = <String, dynamic>{
      for (final entry in fields.entries)
        if (entry.value != null && entry.value!.trim().isNotEmpty)
          entry.key: entry.value,
    };

    if (imagePath != null && imagePath.isNotEmpty) {
      final fileName =
          imageName ??
          imagePath.split('/').where((segment) => segment.isNotEmpty).last;
      cleaned['image'] = await MultipartFile.fromFile(
        imagePath,
        filename: fileName,
      );
      return FormData.fromMap(cleaned);
    }

    return cleaned;
  }

  Map<String, dynamic> _extractObject(dynamic data, String key) {
    if (data is Map<String, dynamic>) {
      if (data[key] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(data[key] as Map);
      }
      return Map<String, dynamic>.from(data);
    }
    throw Exception('Unexpected response shape for $key');
  }
}
