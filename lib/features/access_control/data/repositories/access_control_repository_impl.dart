import 'package:mobile_app/core/errors/api_exception.dart';
import 'package:mobile_app/core/data/api_client.dart';

import '../datasources/access_control_remote_data_source.dart';
import '../../domain/entities/access_entities.dart';
import '../../domain/repositories/access_control_repository.dart';
import '../models/access_models.dart';

class AccessControlRepositoryImpl implements AccessControlRepository {
  AccessControlRepositoryImpl(ApiClient api)
    : _remote = AccessControlRemoteDataSource(api);

  final AccessControlRemoteDataSource _remote;

  @override
  Future<List<AccessRole>> roles() => _guard(() async {
    final data = await _remote.roles();
    return (data['roles'] as List)
        .map(
          (item) => accessRoleFromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  });

  @override
  Future<List<AccessPermission>> permissions() => _guard(() async {
    final data = await _remote.permissions();
    return (data['permissions'] as List)
        .map(
          (item) =>
              accessPermissionFromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  });

  @override
  Future<void> createRole(String name, List<String> permissions) =>
      _guard(() async {
        await _remote.createRole(name, permissions);
      });

  @override
  Future<void> updateRole(int id, String name, List<String> permissions) =>
      _guard(() async {
        await _remote.updateRole(id, name, permissions);
      });

  @override
  Future<void> deleteRole(int id) => _guard(() => _remote.deleteRole(id));

  @override
  Future<void> createPermission(String name) =>
      _guard(() => _remote.createPermission(name));

  @override
  Future<void> updatePermission(int id, String name) =>
      _guard(() => _remote.updatePermission(id, name));

  @override
  Future<void> deletePermission(int id) =>
      _guard(() => _remote.deletePermission(id));

  @override
  Future<void> assignRoles(int oauthUserId, List<String> roles) =>
      _guard(() => _remote.assignRoles(oauthUserId, roles));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
