import 'package:dio/dio.dart';

import '../../../../core/data/api_client.dart';
import '../../../../core/config/api_endpoints.dart';

class AccessControlRemoteDataSource {
  AccessControlRemoteDataSource(this._api);

  final ApiClient _api;
  Dio get dio => _api.dio;

  Future<Map<String, dynamic>> roles() async {
    final response = await dio.get<Map<String, dynamic>>(
      ApiEndpoints.accessControlRoles,
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> permissions() async {
    final response = await dio.get<Map<String, dynamic>>(
      ApiEndpoints.accessControlPermissions,
    );
    return response.data!;
  }

  Future<void> createRole(String name, List<String> permissions) => dio.post(
    ApiEndpoints.accessControlRoles,
    data: {'name': name, 'permissions': permissions},
  );

  Future<void> updateRole(int id, String name, List<String> permissions) =>
      dio.patch(
        ApiEndpoints.accessControlRole(id),
        data: {'name': name, 'permissions': permissions},
      );

  Future<void> deleteRole(int id) =>
      dio.delete(ApiEndpoints.accessControlRole(id));

  Future<void> createPermission(String name) =>
      dio.post(ApiEndpoints.accessControlPermissions, data: {'name': name});

  Future<void> updatePermission(int id, String name) =>
      dio.patch(ApiEndpoints.accessControlPermission(id), data: {'name': name});

  Future<void> deletePermission(int id) =>
      dio.delete(ApiEndpoints.accessControlPermission(id));

  Future<void> assignRoles(int oauthUserId, List<String> roles) => dio.put(
    ApiEndpoints.accessControlUserRoles(oauthUserId),
    data: {'roles': roles},
  );
}
