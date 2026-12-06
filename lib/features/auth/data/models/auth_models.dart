import '../../domain/entities/auth_session.dart';
import '../../domain/entities/user.dart';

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

AuthSession sessionFromJson(Map<String, dynamic> json) {
  return AuthSession(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    user: userFromJson(Map<String, dynamic>.from(json['user'] as Map)),
  );
}
