/// API exception models for handling Laravel backend error responses
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final Map<String, List<String>>? validationErrors;
  final dynamic data;

  ApiException({
    this.statusCode,
    required this.message,
    this.validationErrors,
    this.data,
  });

  /// Whether this is a validation error (422)
  bool get isValidationError => statusCode == 422 && validationErrors != null;

  /// Whether this is an authentication error (401)
  bool get isAuthError => statusCode == 401;

  /// Whether this is a not found error (404)
  bool get isNotFoundError => statusCode == 404;

  /// Whether this is a conflict error (409)
  bool get isConflictError => statusCode == 409;

  /// Whether this is a server error (500+)
  bool get isServerError => statusCode != null && statusCode! >= 500;

  /// Get first validation error message for a field
  String? getFieldError(String fieldName) {
    return validationErrors?[fieldName]?.first;
  }

  /// Get all validation error messages as a single string
  String get validationMessage {
    if (validationErrors == null || validationErrors!.isEmpty) {
      return message;
    }

    final errors = <String>[];
    validationErrors!.forEach((field, messages) {
      for (final msg in messages) {
        // Translate untranslated validation keys to user-friendly Arabic messages
        final translatedMsg = _translateValidationMessage(field, msg);
        errors.add(translatedMsg);
      }
    });

    return errors.join('\n');
  }

  /// Translate validation message keys to user-friendly Arabic messages
  String _translateValidationMessage(String field, String message) {
    // If message is already in Arabic or is a proper sentence, return it
    if (!message.startsWith('validation.') && !message.contains('.')) {
      return message;
    }

    // Map common validation keys to Arabic messages
    final translations = <String, String>{
      'validation.unique': 'هذا ${_translateFieldName(field)} مستخدم بالفعل',
      'validation.required': 'حقل ${_translateFieldName(field)} مطلوب',
      'validation.email':
          'يجب أن يكون ${_translateFieldName(field)} بريدًا إلكترونيًا صحيحًا',
      'validation.min.string':
          '${_translateFieldName(field)} يجب أن يكون على الأقل {min} أحرف',
      'validation.confirmed': '${_translateFieldName(field)} غير متطابق',
      'validation.max.string':
          '${_translateFieldName(field)} يجب ألا يتجاوز {max} حرفًا',
      'validation.numeric': '${_translateFieldName(field)} يجب أن يكون رقمًا',
      'validation.string': '${_translateFieldName(field)} يجب أن يكون نصًا',
    };

    // Check for exact match
    if (translations.containsKey(message)) {
      return translations[message]!;
    }

    // Check for partial match (e.g., "validation.min")
    for (final key in translations.keys) {
      if (message.startsWith(key)) {
        return translations[key]!;
      }
    }

    // Fallback: return the message as is
    return message;
  }

  /// Translate field names to Arabic
  String _translateFieldName(String field) {
    final fieldNames = <String, String>{
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'password_confirmation': 'تأكيد كلمة المرور',
      'name': 'الاسم',
      'phone': 'رقم الهاتف',
      'age': 'العمر',
      'height': 'الطول',
      'weight': 'الوزن',
      'goal': 'الهدف',
      'level': 'المستوى',
      'body_type': 'نوع الجسم',
    };

    return fieldNames[field] ?? field;
  }

  /// Parse DioException into ApiException
  static ApiException fromDioError(dynamic error) {
    // Handle network/timeout errors
    if (error.response == null) {
      return ApiException(message: 'خطأ في الاتصال. تحقق من اتصالك بالإنترنت.');
    }

    final response = error.response!;
    final statusCode = response.statusCode ?? 500;
    final data = response.data;

    // Parse JSON response
    if (data is Map<String, dynamic>) {
      // Validation error (422)
      if (statusCode == 422 && data.containsKey('errors')) {
        final validationErrors = <String, List<String>>{};
        final errorsData = data['errors'] as Map<String, dynamic>?;

        if (errorsData != null) {
          errorsData.forEach((key, value) {
            if (value is List) {
              validationErrors[key] = value.cast<String>();
            }
          });
        }

        return ApiException(
          statusCode: statusCode,
          message: data['message'] as String? ?? 'البيانات المدخلة غير صحيحة.',
          validationErrors: validationErrors,
        );
      }

      // Authentication error (401)
      if (statusCode == 401) {
        return ApiException(
          statusCode: statusCode,
          message: data['message'] as String? ?? 'بيانات الاعتماد غير صحيحة.',
        );
      }

      // Not found error (404)
      if (statusCode == 404) {
        return ApiException(
          statusCode: statusCode,
          message: data['message'] as String? ?? 'لم يتم العثور على المورد.',
        );
      }

      // Bad request (400)
      if (statusCode == 400) {
        return ApiException(
          statusCode: statusCode,
          message: data['message'] as String? ?? 'طلب غير صحيح.',
          data: data,
        );
      }

      // Conflict (409)
      if (statusCode == 409) {
        return ApiException(
          statusCode: statusCode,
          message: data['message'] as String? ?? 'تعارض في البيانات.',
          data: data,
        );
      }

      // Generic error with message
      if (data.containsKey('message')) {
        return ApiException(
          statusCode: statusCode,
          message: data['message'] as String,
          data: data,
        );
      }
    }

    // Fallback for unknown errors
    return ApiException(
      statusCode: statusCode,
      message: 'حدث خطأ غير متوقع. حاول مرة أخرى.',
    );
  }

  @override
  String toString() {
    if (isValidationError) {
      return validationMessage;
    }
    return message;
  }
}
