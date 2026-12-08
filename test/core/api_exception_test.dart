import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/config/api_endpoints.dart';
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

  test('does not expose server details for a 500 response', () {
    final request = RequestOptions(path: '/users');
    final exception = ApiException.fromDio(
      DioException(
        requestOptions: request,
        response: Response<String>(
          requestOptions: request,
          statusCode: 500,
          data: 'database password: secret',
        ),
      ),
    );

    expect(exception.statusCode, 500);
    expect(exception.message, isNot(contains('secret')));
    expect(exception.message, contains('temporarily unavailable'));
  });

  test('handles non-list validation details without masking the API error', () {
    final request = RequestOptions(path: '/auth/login');
    final exception = ApiException.fromDio(
      DioException(
        requestOptions: request,
        response: Response<Map<String, dynamic>>(
          requestOptions: request,
          statusCode: 422,
          data: {
            'message': 'Invalid credentials.',
            'errors': {'email': 'Account was not found.'},
          },
        ),
      ),
    );

    expect(exception.message, 'Invalid credentials.');
    expect(exception.errors['email'], ['Account was not found.']);
  });

  test('preserves a safe login failure message', () {
    final request = RequestOptions(path: ApiEndpoints.authLogin);
    final exception = ApiException.fromDio(
      DioException(
        requestOptions: request,
        response: Response<Map<String, dynamic>>(
          requestOptions: request,
          statusCode: 401,
          data: {'message': 'Invalid email or password.'},
        ),
      ),
    );

    expect(exception.message, 'Invalid email or password.');
  });

  test('does not expose non-Dio internal errors', () {
    final exception = ApiException.fromDio(
      StateError('request included bearer token'),
    );

    expect(
      exception.message,
      'Something went wrong. Please try again or contact support.',
    );
    expect(exception.message, isNot(contains('bearer')));
  });

  test('maps send timeouts to a connection-safe message', () {
    final exception = ApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/users'),
        type: DioExceptionType.sendTimeout,
      ),
    );

    expect(exception.message, 'The API is unavailable. Check your connection.');
  });
}
