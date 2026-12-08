import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'token_storage.dart';

class ApiClient {
  ApiClient(this._tokenStorage, [Dio? dio])
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: AppConfig.connectTimeout,
              sendTimeout: AppConfig.sendTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: const {'Accept': 'application/json'},
            ),
          ) {
    if (dio == null) {
      this.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await _tokenStorage.accessToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
        ),
      );
    }
  }

  final TokenStorage _tokenStorage;
  final Dio dio;
}
