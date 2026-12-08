import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/config/app_config.dart';

void main() {
  group('AppConfig.validateBaseUrl', () {
    test('accepts a development HTTP origin', () {
      expect(
        () => AppConfig.validateBaseUrl(
          'http://127.0.0.1:8080',
          isRelease: false,
        ),
        returnsNormally,
      );
    });

    test('requires HTTPS for release builds', () {
      expect(
        () => AppConfig.validateBaseUrl(
          'http://api.example.com',
          isRelease: true,
        ),
        throwsStateError,
      );
    });

    test('rejects endpoint paths, credentials, and query strings', () {
      for (final value in [
        'https://api.example.com/api/v1',
        'https://user:password@api.example.com',
        'https://api.example.com?debug=true',
      ]) {
        expect(
          () => AppConfig.validateBaseUrl(value, isRelease: true),
          throwsStateError,
          reason: value,
        );
      }
    });
  });
}
