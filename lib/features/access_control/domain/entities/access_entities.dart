class AccessRole {
  const AccessRole({
    required this.id,
    required this.name,
    required this.permissions,
  });

  final int id;
  final String name;
  final List<String> permissions;
}

class AccessPermission {
  const AccessPermission({required this.id, required this.name});

  final int id;
  final String name;
}
