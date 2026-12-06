import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/config/api_endpoints.dart';

void main() {
  test('uses the client-api v1 route contract', () {
    expect(ApiEndpoints.authClient, '/api/v1/auth/client');
    expect(ApiEndpoints.authSignup, '/api/v1/auth/signup');
    expect(ApiEndpoints.authLogin, '/api/v1/auth/login');
    expect(ApiEndpoints.authRefresh, '/api/v1/auth/token/refresh');
    expect(ApiEndpoints.authTwoFactorVerify, '/api/v1/auth/two-factor/verify');
    expect(ApiEndpoints.authMe, '/api/v1/auth/me');
    expect(ApiEndpoints.authLogout, '/api/v1/auth/logout');
    expect(ApiEndpoints.authTwoFactor, '/api/v1/auth/two-factor');
    expect(
      ApiEndpoints.authTwoFactorConfirm,
      '/api/v1/auth/two-factor/confirm',
    );
    expect(ApiEndpoints.users, '/api/v1/users');
    expect(ApiEndpoints.user(42), '/api/v1/users/42');
    expect(ApiEndpoints.accessControlRoles, '/api/v1/access-control/roles');
    expect(
      ApiEndpoints.accessControlPermissions,
      '/api/v1/access-control/permissions',
    );
    expect(
      ApiEndpoints.accessControlUserRoles(42),
      '/api/v1/access-control/users/42/roles',
    );
  });
}
