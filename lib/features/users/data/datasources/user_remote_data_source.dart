import 'package:dio/dio.dart';

import '../../../../core/data/api_client.dart';
import '../../../../core/config/api_endpoints.dart';

class UserRemoteDataSource {
  UserRemoteDataSource(this._api);

  final ApiClient _api;
  Dio get dio => _api.dio;

  Future<Map<String, dynamic>> list({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
  }) async {
    final response = await dio.get<Map<String, dynamic>>(
      ApiEndpoints.users,
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> get(int id) async {
    final response = await dio.get<Map<String, dynamic>>(ApiEndpoints.user(id));
    return response.data!;
  }

  Future<void> update(
    int id, {
    String? firstName,
    String? middleName,
    String? lastName,
    String? status,
    String? emailVerifiedAt,
  }) {
    final data = <String, dynamic>{};
    if (firstName != null) data['first_name'] = firstName;
    if (middleName != null) data['middle_name'] = middleName;
    if (lastName != null) data['last_name'] = lastName;
    if (status != null) data['status'] = status;
    if (emailVerifiedAt != null) data['email_verified_at'] = emailVerifiedAt;
    return dio.patch(ApiEndpoints.user(id), data: data);
  }

  Future<void> delete(int id) => dio.delete(ApiEndpoints.user(id));
}
