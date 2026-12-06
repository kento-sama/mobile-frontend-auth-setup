import '../../domain/entities/access_entities.dart';

AccessRole accessRoleFromJson(Map<String, dynamic> json) {
  final permissions = json['permissions'] is List
      ? (json['permissions'] as List)
            .map(
              (item) => item is Map
                  ? item['name']?.toString() ?? ''
                  : item.toString(),
            )
            .where((name) => name.isNotEmpty)
            .toList()
      : <String>[];
  return AccessRole(
    id: json['id'] as int,
    name: json['name'] as String,
    permissions: permissions,
  );
}

AccessPermission accessPermissionFromJson(Map<String, dynamic> json) =>
    AccessPermission(id: json['id'] as int, name: json['name'] as String);
