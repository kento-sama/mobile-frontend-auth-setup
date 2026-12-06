import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errors = const {}});

  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  factory ApiException.fromDio(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final rawErrors = data['errors'];
        final errors = <String, List<String>>{};
        if (rawErrors is Map) {
          for (final entry in rawErrors.entries) {
            errors[entry.key.toString()] =
                (entry.value as List?)
                    ?.map((value) => value.toString())
                    .toList() ??
                [];
          }
        }
        return ApiException(
          (data['message'] ?? 'The request could not be completed.').toString(),
          statusCode: error.response?.statusCode,
          errors: errors,
        );
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return const ApiException(
          'The API is unavailable. Check your connection.',
        );
      }
    }
    return ApiException(error.toString());
  }

  @override
  String toString() => message;
}
