import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/data/providers.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  ),
);

class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() => ref.watch(authRepositoryProvider).restore();

  Future<LoginOutcome> login(String email, String password) async {
    final outcome = await ref
        .read(authRepositoryProvider)
        .login(email, password);
    if (outcome case LoginSuccess(:final session)) {
      state = AsyncData(session);
    }
    return outcome;
  }

  Future<void> signup({
    required String firstName,
    required String middleName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final session = await ref
        .read(authRepositoryProvider)
        .signup(
          firstName: firstName,
          middleName: middleName,
          lastName: lastName,
          email: email,
          password: password,
          passwordConfirmation: password,
        );
    state = AsyncData(session);
  }

  Future<void> verifyTwoFactor(String token, String code) async {
    final session = await ref
        .read(authRepositoryProvider)
        .verifyTwoFactor(token, code);
    state = AsyncData(session);
  }

  Future<void> refreshIdentity() async {
    final current = state.value;
    if (current == null) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).me();
      return AuthSession(
        accessToken: current.accessToken,
        refreshToken: current.refreshToken,
        user: user,
      );
    });
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);
