import 'user.dart';

class AuthSession {
  const AuthSession({required this.user});

  final User user;
}

class TwoFactorChallenge {
  const TwoFactorChallenge({
    required this.token,
    required this.method,
    required this.expiresIn,
  });

  final String token;
  final String method;
  final int expiresIn;
}

sealed class LoginOutcome {
  const LoginOutcome();
}

class LoginSuccess extends LoginOutcome {
  const LoginSuccess(this.session);

  final AuthSession session;
}

class LoginChallenge extends LoginOutcome {
  const LoginChallenge(this.challenge);

  final TwoFactorChallenge challenge;
}
