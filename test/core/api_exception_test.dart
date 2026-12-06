import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/errors/api_exception.dart';

void main() {
  test('maps a Laravel validation response', () {
    final exception = ApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/auth/login'),
          statusCode: 422,
          data: {
            'message': 'The email field is required.',
            'errors': {
              'email': ['The email field is required.'],
            },
          },
        ),
      ),
    );

    expect(exception.statusCode, 422);
    expect(exception.errors['email'], ['The email field is required.']);
  });
}
