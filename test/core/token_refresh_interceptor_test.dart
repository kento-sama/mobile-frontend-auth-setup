import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/config/api_endpoints.dart';
import 'package:mobile_app/core/data/token_refresh_interceptor.dart';
import 'package:mobile_app/core/data/token_storage.dart';

void main() {
  test('refreshes and retries a protected request once', () async {
    final storage = _MemoryTokenStorage(
      accessToken: 'expired',
      refreshToken: 'refresh-1',
    );
    final refreshAdapter = _CallbackAdapter((options) async {
      expect(options.path, ApiEndpoints.authRefresh);
      expect(options.data, {ApiEndpoints.refreshTokenField: 'refresh-1'});
      return _jsonResponse(200, {
        'access_token': 'access-2',
        'refresh_token': 'refresh-2',
      });
    });
    var protectedRequests = 0;
    final apiAdapter = _CallbackAdapter((options) async {
      protectedRequests++;
      if (options.headers['Authorization'] == 'Bearer expired') {
        return _jsonResponse(401, {'message': 'Unauthenticated.'});
      }
      expect(options.headers['Authorization'], 'Bearer access-2');
      return _jsonResponse(200, {'ok': true});
    });
    final dio = _dio(apiAdapter);
    final refreshDio = _dio(refreshAdapter);
    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        tokens: storage,
      ),
    );

    final response = await dio.get<Map<String, dynamic>>('/api/v1/users');

    expect(response.statusCode, 200);
    expect(protectedRequests, 2);
    expect(storage.savedAccessToken, 'access-2');
    expect(storage.savedRefreshToken, 'refresh-2');
  });

  test('clears credentials for an invalid refresh response', () async {
    final storage = _MemoryTokenStorage(
      accessToken: 'expired',
      refreshToken: 'refresh-1',
    );
    final dio = _dio(
      _CallbackAdapter(
        (_) async => _jsonResponse(401, {'message': 'Unauthenticated.'}),
      ),
    );
    final refreshDio = _dio(
      _CallbackAdapter((_) async => _jsonResponse(200, {'data': {}})),
    );
    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        tokens: storage,
      ),
    );

    await expectLater(
      dio.get<void>('/api/v1/users'),
      throwsA(isA<DioException>()),
    );
    expect(storage.wasCleared, isTrue);
  });

  test(
    'does not attach or refresh credentials for a public endpoint',
    () async {
      final storage = _MemoryTokenStorage(
        accessToken: 'access',
        refreshToken: 'refresh',
      );
      var refreshCalls = 0;
      final dio = _dio(
        _CallbackAdapter((options) async {
          expect(options.headers, isNot(contains('Authorization')));
          return _jsonResponse(401, {'message': 'Invalid credentials.'});
        }),
      );
      final refreshDio = _dio(
        _CallbackAdapter((_) async {
          refreshCalls++;
          return _jsonResponse(500, {});
        }),
      );
      dio.interceptors.add(
        TokenRefreshInterceptor(
          dio: dio,
          refreshDio: refreshDio,
          tokens: storage,
        ),
      );

      await expectLater(
        dio.post<void>(ApiEndpoints.authLogin, data: const {}),
        throwsA(isA<DioException>()),
      );
      expect(refreshCalls, 0);
      expect(storage.wasCleared, isFalse);
    },
  );
}

Dio _dio(HttpClientAdapter adapter) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.example.com',
      validateStatus: (status) => status != null && status < 400,
    ),
  );
  dio.httpClientAdapter = adapter;
  return dio;
}

ResponseBody _jsonResponse(int statusCode, Object body) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

typedef AdapterCallback = Future<ResponseBody> Function(RequestOptions options);

class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this.callback);

  final AdapterCallback callback;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => callback(options);

  @override
  void close({bool force = false}) {}
}

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage({String? accessToken, String? refreshToken})
    : accessTokenValue = accessToken,
      refreshTokenValue = refreshToken,
      savedAccessToken = accessToken,
      savedRefreshToken = refreshToken;

  String? accessTokenValue;
  String? refreshTokenValue;
  String? savedAccessToken;
  String? savedRefreshToken;
  bool wasCleared = false;

  @override
  Future<String?> accessToken() async => accessTokenValue;

  @override
  Future<String?> refreshToken() async => refreshTokenValue;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    accessTokenValue = accessToken;
    refreshTokenValue = refreshToken;
    savedAccessToken = accessToken;
    savedRefreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessTokenValue = null;
    refreshTokenValue = null;
    wasCleared = true;
  }
}
