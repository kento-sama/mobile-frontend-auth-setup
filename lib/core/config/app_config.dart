import 'package:envied/envied.dart';

part 'app_config.g.dart';

@Envied(path: '.env', obfuscate: true)
abstract final class AppConfig {
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'http://127.0.0.1:8080')
  static final String apiBaseUrl = _AppConfig.apiBaseUrl;

  static const connectTimeout = Duration(seconds: 8);
  static const receiveTimeout = Duration(seconds: 20);
}
