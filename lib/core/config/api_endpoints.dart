class ApiEndpoints {
  const ApiEndpoints._();

  static const authClient = '/api/v1/auth/client';
  static const authSignup = '/api/v1/auth/signup';
  static const authLogin = '/api/v1/auth/login';
  static const authRefresh = '/api/v1/auth/token/refresh';
  static const authMe = '/api/v1/auth/me';
  static const authLogout = '/api/v1/auth/logout';
  static const authTwoFactor = '/api/v1/auth/two-factor';
  static const authTwoFactorConfirm = '/api/v1/auth/two-factor/confirm';
  static const authTwoFactorVerify = '/api/v1/auth/two-factor/verify';
  static const refreshTokenField = 'refresh_token';
  static const publicAuth = {
    authClient,
    authSignup,
    authLogin,
    authRefresh,
    authTwoFactorVerify,
  };

  static bool isPublicAuth(String path) {
    final endpoint = Uri.tryParse(path)?.path ?? path;
    return publicAuth.contains(endpoint);
  }

  static const users = '/api/v1/users';
  static String user(int id) => '/api/v1/users/$id';

  static const accessControlRoles = '/api/v1/access-control/roles';
  static String accessControlRole(int id) => '/api/v1/access-control/roles/$id';
  static const accessControlPermissions = '/api/v1/access-control/permissions';
  static String accessControlPermission(int id) =>
      '/api/v1/access-control/permissions/$id';
  static String accessControlUserRoles(int oauthId) =>
      '/api/v1/access-control/users/$oauthId/roles';
}
