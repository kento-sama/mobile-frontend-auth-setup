import 'package:dio/dio.dart';

import '../config/api_endpoints.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errors = const {}});

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  factory ApiException.fromDio(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      final statusCode = error.response?.statusCode;
      final isPublicAuth = ApiEndpoints.isPublicAuth(error.requestOptions.path);
      if (statusCode == 401 && !isPublicAuth) {
        return const ApiException(
          'Your session has expired. Please sign in again.',
          statusCode: 401,
        );
      }
      if (statusCode == 403 && !isPublicAuth) {
        return const ApiException(
          'You do not have permission to perform this action.',
          statusCode: 403,
        );
      }
      if (statusCode != null && statusCode >= 500) {
        return ApiException(
          'The service is temporarily unavailable. Please try again.',
          statusCode: statusCode,
        );
      }
      if (data is Map) {
        final rawErrors = data['errors'];
        final errors = <String, List<String>>{};
        if (rawErrors is Map) {
          for (final entry in rawErrors.entries) {
            final values = entry.value;
            errors[entry.key.toString()] = values is Iterable
                ? values.map((value) => value.toString()).toList()
                : values == null
                ? const []
                : [values.toString()];
          }
        }
        final rawMessage = data['message'];
        final message = rawMessage is String && rawMessage.isNotEmpty
            ? _boundedMessage(rawMessage)
            : 'The request could not be completed.';
        return ApiException(message, statusCode: statusCode, errors: errors);
      }
      if (error.type == DioExceptionType.cancel) {
        return const ApiException('The request was cancelled.');
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.badCertificate) {
        return const ApiException(
          'The API is unavailable. Check your connection.',
        );
      }
    }
    return const ApiException(
      'Something went wrong. Please try again or contact support.',
    );
  }

  @override
  String toString() => message;

  static String _boundedMessage(String message) {
    const maximumLength = 500;
    final normalized = message.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.length <= maximumLength) return normalized;
    return '${normalized.substring(0, maximumLength)}…';
  }
}
