import 'package:dio/dio.dart';

import '../../../../core/data/api_client.dart';
import '../../../../core/config/api_endpoints.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);

  final ApiClient _api;
  Dio get dio => _api.dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.authLogin,
      data: {'email': email, 'password': password},
    );
    return {'status': response.statusCode, 'data': response.data};
  }

  Future<Map<String, dynamic>> signup({
    required String firstName,
    required String middleName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.authSignup,
      data: {
        'first_name': firstName,
        'middle_name': middleName,
        'last_name': lastName,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> verifyTwoFactor(
    String challengeToken,
    String code,
  ) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.authTwoFactorVerify,
      data: {'challenge_token': challengeToken, 'code': code},
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> me() async {
    final response = await dio.get<Map<String, dynamic>>(ApiEndpoints.authMe);
    return response.data!;
  }

  Future<void> logout() => dio.post(ApiEndpoints.authLogout);

  Future<Map<String, dynamic>> enableTwoFactor(
    String password,
    String method,
  ) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.authTwoFactor,
      data: {'password': password, 'method': method},
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> confirmAuthenticator(String code) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.authTwoFactorConfirm,
      data: {'code': code},
    );
    return response.data!;
  }

  Future<void> disableTwoFactor(String password) =>
      dio.delete(ApiEndpoints.authTwoFactor, data: {'password': password});

  Future<Map<String, dynamic>> client() async {
    final response = await dio.get<Map<String, dynamic>>(
      ApiEndpoints.authClient,
    );
    return response.data ?? const {};
  }
}
