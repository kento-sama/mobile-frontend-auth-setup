class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.email,
    required this.status,
    required this.roles,
  });

  final int id;
  final String firstName;
  final String middleName;
  final String lastName;
  final String email;
  final String status;
  final List<String> roles;

  String get fullName =>
      [firstName, middleName, lastName]
          .where((part) => part.isNotEmpty)
          .join(' ');
}
