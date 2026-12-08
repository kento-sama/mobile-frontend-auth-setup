import 'package:envied/envied.dart';

part 'app_config.g.dart';

@Envied(path: '.env', obfuscate: true)
abstract final class AppConfig {
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'http://127.0.0.1:8080')
  static final String apiBaseUrl = _AppConfig.apiBaseUrl;

  static const connectTimeout = Duration(seconds: 8);
  static const sendTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 20);

  static void validate({required bool isRelease}) {
    validateBaseUrl(apiBaseUrl, isRelease: isRelease);
  }

  static void validateBaseUrl(String value, {required bool isRelease}) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.userInfo.isNotEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw StateError(
        'API_BASE_URL must be an origin such as https://api.example.com.',
      );
    }
    if (isRelease && uri.scheme != 'https') {
      throw StateError('Release builds require an HTTPS API_BASE_URL.');
    }
  }
}
