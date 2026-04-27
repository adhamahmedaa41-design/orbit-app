import 'package:dio/dio.dart';

class ApiErrorHandler {
  ApiErrorHandler._();

  static String extractMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      return data['message'] ?? data['error'] ?? 'An error occurred';
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Check your network.';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'Cannot connect to server.';
    }
    return 'An unexpected error occurred';
  }

  static Map<String, String>? extractValidationErrors(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['errors'] != null) {
      if (data['errors'] is Map) {
        return Map<String, String>.from(data['errors']);
      }
      if (data['errors'] is List) {
        return {'general': (data['errors'] as List).join(', ')};
      }
    }
    return null;
  }
}
