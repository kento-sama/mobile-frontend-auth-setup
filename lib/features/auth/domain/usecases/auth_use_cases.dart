import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RestoreSession {
  const RestoreSession(this.repository);
  final AuthRepository repository;

  Future<AuthSession?> call() => repository.restore();
}

class Logout {
  const Logout(this.repository);
  final AuthRepository repository;

  Future<void> call() => repository.logout();
}

class Login {
  const Login(this.repository);
  final AuthRepository repository;

  Future<LoginOutcome> call(String email, String password) =>
      repository.login(email, password);
}

class Signup {
  const Signup(this.repository);
  final AuthRepository repository;

  Future<AuthSession> call({
    required String firstName,
    required String middleName,
    required String lastName,
    required String email,
    required String password,
  }) => repository.signup(
    firstName: firstName,
    middleName: middleName,
    lastName: lastName,
    email: email,
    password: password,
    passwordConfirmation: password,
  );
}
