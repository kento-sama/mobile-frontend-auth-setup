import '../entities/access_entities.dart';
import '../repositories/access_control_repository.dart';

class ListAccessRoles {
  const ListAccessRoles(this.repository);
  final AccessControlRepository repository;

  Future<List<AccessRole>> call() => repository.roles();
}

class ListAccessPermissions {
  const ListAccessPermissions(this.repository);
  final AccessControlRepository repository;

  Future<List<AccessPermission>> call() => repository.permissions();
}

class CreateAccessRole {
  const CreateAccessRole(this.repository);
  final AccessControlRepository repository;
  Future<void> call(String name, List<String> permissions) =>
      repository.createRole(name, permissions);
}

class UpdateAccessRole {
  const UpdateAccessRole(this.repository);
  final AccessControlRepository repository;
  Future<void> call(int id, String name, List<String> permissions) =>
      repository.updateRole(id, name, permissions);
}

class AssignUserRoles {
  const AssignUserRoles(this.repository);
  final AccessControlRepository repository;
  Future<void> call(int oauthId, List<String> roles) =>
      repository.assignRoles(oauthId, roles);
}
