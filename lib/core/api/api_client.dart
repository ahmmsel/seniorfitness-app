import 'dart:convert';

import 'package:app/core/api/api_exception.dart';
import 'package:app/core/api/endpoint.dart';
import 'package:app/core/storage/secure_storage.dart';
import 'package:dio/dio.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._();
  factory ApiClient() => _instance;
  ApiClient._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Endpoint.baseUrl,
      connectTimeout: Duration(milliseconds: Endpoint.connectionTimeout),
      receiveTimeout: Duration(milliseconds: Endpoint.receiveTimeout),
      contentType: 'application/json',
      headers: {
        'Accept': 'application/json',
        'Accept-Language': 'ar', // Request Arabic responses from server
      },
    ),
  );

  final SecureStorage _secureStorage = SecureStorage();

  void _initializeInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.getAuthToken();

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Debug: log outgoing requests and whether an auth token exists
          try {
            final masked = token == null ? 'no-token' : 'token-present';
            // Avoid printing the full token value in logs
            // Print method, uri and whether auth header will be sent
            // ignore: avoid_print
            print(
              'ApiClient -> ${options.method} ${options.uri} [$masked] headers: ${options.headers.keys}',
            );
            // Debug: log request data
            if (options.data != null) {
              // ignore: avoid_print
              print('ApiClient request data: ${options.data}');
            }
            if (token != null) {
              try {
                final parts = token.split('.');
                if (parts.length >= 2) {
                  final payload = parts[1];
                  final normalized = base64Url.normalize(payload);
                  final decoded = utf8.decode(base64Url.decode(normalized));
                  // ignore: avoid_print
                  print('ApiClient token claims: $decoded');
                }
              } catch (_) {}
            }
          } catch (_) {}

          return handler.next(options);
        },
        onResponse: (response, handler) {
          try {
            // ignore: avoid_print
            print(
              'ApiClient <- ${response.requestOptions.method} ${response.requestOptions.uri} status: ${response.statusCode}',
            );
            try {
              // ignore: avoid_print
              print('ApiClient response body: ${response.data}');
            } catch (_) {}
          } catch (_) {}
          return handler.next(response);
        },
        onError: (error, handler) {
          try {
            final req = error.requestOptions;
            // ignore: avoid_print
            print(
              'ApiClient !! ${req.method} ${req.uri} error: ${error.response?.statusCode} ${error.message}',
            );
            try {
              // ignore: avoid_print
              print('ApiClient error body: ${error.response?.data}');
            } catch (_) {}
          } catch (_) {}
          return handler.reject(error);
        },
      ),
    );
  }

  bool _initialized = false;

  Dio get dio {
    if (!_initialized) {
      _initializeInterceptors();
      _initialized = true;
    }
    return _dio;
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Response> post(String path, {dynamic data, Options? options}) async {
    try {
      return await dio.post(path, data: data, options: options);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Response> put(String path, {dynamic data, Options? options}) async {
    try {
      return await dio.put(path, data: data, options: options);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Response> delete(String path, {dynamic data, Options? options}) async {
    try {
      return await dio.delete(path, data: data, options: options);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
