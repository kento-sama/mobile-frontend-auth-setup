class User {
  const User({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.email,
    required this.status,
    required this.twoFactorMethod,
    required this.roles,
    required this.permissions,
  });

  final int id;
  final String firstName;
  final String middleName;
  final String lastName;

  String get fullName =>
      [firstName, middleName, lastName]
          .where((part) => part.isNotEmpty)
          .join(' ');
  final String email;
  final String status;
  final String twoFactorMethod;
  final List<String> roles;
  final List<String> permissions;

  bool can(String permission) => permissions.contains(permission);
}
