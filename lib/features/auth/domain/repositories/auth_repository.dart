import '../entities/auth_session.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<LoginOutcome> login(String email, String password);
  Future<AuthSession?> restore();
  Future<AuthSession> signup({
    required String firstName,
    required String middleName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  });
  Future<AuthSession> verifyTwoFactor(String challengeToken, String code);
  Future<User> me();
  Future<void> logout();
  Future<Map<String, dynamic>> enableTwoFactor(String password, String method);
  Future<Map<String, dynamic>> confirmAuthenticator(String code);
  Future<void> disableTwoFactor(String password);
}
