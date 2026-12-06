import '../entities/access_entities.dart';

abstract interface class AccessControlRepository {
  Future<List<AccessRole>> roles();
  Future<List<AccessPermission>> permissions();
  Future<void> createRole(String name, List<String> permissions);
  Future<void> updateRole(int id, String name, List<String> permissions);
  Future<void> deleteRole(int id);
  Future<void> createPermission(String name);
  Future<void> updatePermission(int id, String name);
  Future<void> deletePermission(int id);
  Future<void> assignRoles(int oauthUserId, List<String> roles);
}
