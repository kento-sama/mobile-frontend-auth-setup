import 'dart:developer' as developer;

import 'package:mobile_app/core/errors/api_exception.dart';
import 'package:mobile_app/core/data/api_client.dart';
import 'package:mobile_app/core/data/token_storage.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_models.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(ApiClient api, this._storage)
    : _remote = AuthRemoteDataSource(api);

  final TokenStorage _storage;
  final AuthRemoteDataSource _remote;

  @override
  Future<LoginOutcome> login(String email, String password) async {
    try {
      final response = await _remote.login(email, password);
      if (response['status'] == 202) {
        final challenge = Map<String, dynamic>.from(
          Map<String, dynamic>.from(response['data'] as Map)['two_factor']
              as Map,
        );
        return LoginChallenge(
          TwoFactorChallenge(
            token: challenge['challenge_token'] as String,
            method: challenge['method'] as String,
            expiresIn: challenge['expires_in'] as int,
          ),
        );
      }
      return LoginSuccess(
        await _persist(
          response['data'] as Map<String, dynamic>? ?? <String, dynamic>{},
        ),
      );
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<AuthSession?> restore() async {
    final access = await _storage.accessToken();
    final refresh = await _storage.refreshToken();
    if (access == null || refresh == null) return null;
    try {
      return AuthSession(
        accessToken: access,
        refreshToken: refresh,
        user: await me(),
      );
    } on ApiException catch (error) {
      developer.log(
        'Could not restore session: ${error.message}',
        name: 'auth',
      );
      await _storage.clear();
      return null;
    }
  }

  @override
  Future<AuthSession> signup({
    required String firstName,
    required String middleName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final data = await _remote.signup(
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        email: email,
        password: password,
      );
      return await _persist(data);
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<AuthSession> verifyTwoFactor(
    String challengeToken,
    String code,
  ) async {
    try {
      final data = await _remote.verifyTwoFactor(challengeToken, code);
      return await _persist(data);
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<User> me() async {
    try {
      final data = await _remote.me();
      return userFromJson(
        Map<String, dynamic>.from(data['user'] as Map),
        authorization: Map<String, dynamic>.from(data['authorization'] as Map),
      );
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } on Object catch (error) {
      developer.log(
        'Remote logout failed; clearing the local session.',
        name: 'auth',
        error: error,
      );
    } finally {
      await _storage.clear();
    }
  }

  @override
  Future<Map<String, dynamic>> enableTwoFactor(
    String password,
    String method,
  ) async {
    try {
      return await _remote.enableTwoFactor(password, method);
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<Map<String, dynamic>> confirmAuthenticator(String code) async {
    try {
      return await _remote.confirmAuthenticator(code);
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<void> disableTwoFactor(String password) async {
    try {
      await _remote.disableTwoFactor(password);
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<AuthSession> _persist(Map<String, dynamic> data) async {
    final session = sessionFromJson(data);
    await _storage.save(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    final user = await me();
    return AuthSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      user: user,
    );
  }
}
