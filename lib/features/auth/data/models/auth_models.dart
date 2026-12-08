import '../../domain/entities/user.dart';

class AuthTokenPair {
  const AuthTokenPair({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

User userFromJson(
  Map<String, dynamic> json, {
  Map<String, dynamic>? authorization,
}) {
  return User(
    id: json['id'] as int,
    firstName: json['first_name'] as String,
    middleName: (json['middle_name'] ?? '') as String,
    lastName: (json['last_name'] ?? '') as String,
    email: json['email'] as String,
    status: (json['status'] ?? 'active') as String,
    twoFactorMethod: (json['two_factor_method'] ?? 'disabled') as String,
    roles: List<String>.from(authorization?['roles'] ?? const []),
    permissions: List<String>.from(authorization?['permissions'] ?? const []),
  );
}

AuthTokenPair sessionFromJson(Map<String, dynamic> json) {
  return AuthTokenPair(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
  );
}
