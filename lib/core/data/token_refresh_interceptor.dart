import 'package:dio/dio.dart';

import '../config/api_endpoints.dart';
import 'token_storage.dart';

class TokenRefreshInterceptor extends Interceptor {
  TokenRefreshInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._tokens,
  });

  static const _retryKey = 'token_refresh_retry';
  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _tokens;
  Future<String>? _refreshInProgress;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicEndpoint(options.path)) {
      handler.next(options);
      return;
    }
    try {
      final token = await _tokens.accessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          type: DioExceptionType.unknown,
        ),
        true,
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra[_retryKey] == true ||
        _isPublicEndpoint(request.path)) {
      handler.next(err);
      return;
    }

    try {
      final currentAccessToken = await _tokens.accessToken();
      final failedAuthorization = request.headers['Authorization'];
      if (currentAccessToken != null &&
          currentAccessToken.isNotEmpty &&
          failedAuthorization != 'Bearer $currentAccessToken') {
        await _retryWithToken(request, currentAccessToken, handler);
        return;
      }

      final refreshToken = await _tokens.refreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await _tokens.clear();
        handler.next(err);
        return;
      }
      final accessToken = await _refreshAccessToken(refreshToken);
      await _retryWithToken(request, accessToken, handler);
    } on DioException catch (refreshError) {
      if (refreshError.response?.statusCode == 401 ||
          refreshError.response?.statusCode == 403) {
        await _tokens.clear();
      }
      handler.next(err);
    } on Object catch (_) {
      await _tokens.clear();
      handler.next(err);
    }
  }

  Future<void> _retryWithToken(
    RequestOptions request,
    String accessToken,
    ErrorInterceptorHandler handler,
  ) async {
    request.extra[_retryKey] = true;
    request.headers['Authorization'] = 'Bearer $accessToken';
    handler.resolve(await _dio.fetch<dynamic>(request));
  }

  Future<String> _refreshAccessToken(String refreshToken) {
    final inProgress = _refreshInProgress;
    if (inProgress != null) return inProgress;
    final future = _performRefresh(refreshToken);
    _refreshInProgress = future;
    future.then<void>(
      (_) => _clearCompletedRefresh(future),
      onError: (Object _, StackTrace _) => _clearCompletedRefresh(future),
    );
    return future;
  }

  void _clearCompletedRefresh(Future<String> completed) {
    if (identical(_refreshInProgress, completed)) {
      _refreshInProgress = null;
    }
  }

  Future<String> _performRefresh(String refreshToken) async {
    final response = await _refreshDio.post<Map<String, dynamic>>(
      ApiEndpoints.authRefresh,
      data: {ApiEndpoints.refreshTokenField: refreshToken},
    );
    final payload = response.data;
    final data = payload?['data'] is Map
        ? Map<String, dynamic>.from(payload!['data'] as Map)
        : payload;
    final accessToken = data?['access_token'];
    final rotatedRefreshToken = data?['refresh_token'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        rotatedRefreshToken is! String ||
        rotatedRefreshToken.isEmpty) {
      throw const FormatException('Invalid refresh token response.');
    }
    await _tokens.save(
      accessToken: accessToken,
      refreshToken: rotatedRefreshToken,
    );
    return accessToken;
  }

  bool _isPublicEndpoint(String path) => ApiEndpoints.isPublicAuth(path);
}
