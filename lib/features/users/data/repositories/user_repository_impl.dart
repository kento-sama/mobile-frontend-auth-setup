import 'package:mobile_app/core/errors/api_exception.dart';
import 'package:mobile_app/core/data/api_client.dart';
import 'package:mobile_app/core/domain/entities/paginated_result.dart';

import '../datasources/user_remote_data_source.dart';
import '../models/managed_user_model.dart';
import '../../domain/entities/managed_user.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(ApiClient api) : _remote = UserRemoteDataSource(api);

  final UserRemoteDataSource _remote;

  @override
  Future<List<ManagedUser>> list() async {
    try {
      final data = await _remote.list();
      final users = (data['users']['data'] as List)
          .cast<Map<String, dynamic>>();
      return users.map(ManagedUserModel.fromJson).toList();
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<PaginatedResult<ManagedUser>> paginated({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
  }) async {
    try {
      final data = await _remote.list(
        page: page,
        perPage: perPage,
        search: search,
        status: status,
      );
      final users = data['users'] as Map;
      final rows = (users['data'] as List).cast<Map>();
      return PaginatedResult<ManagedUser>(
        items: rows
            .map(
              (row) =>
                  ManagedUserModel.fromJson(Map<String, dynamic>.from(row)),
            )
            .toList(),
        currentPage: users['current_page'] as int? ?? page,
        lastPage: users['last_page'] as int? ?? 1,
        total: users['total'] as int? ?? rows.length,
      );
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<ManagedUser> get(int id) async {
    try {
      final data = await _remote.get(id);
      return ManagedUserModel.fromJson(
        Map<String, dynamic>.from(data['user'] as Map),
      );
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<void> update(
    int id, {
    String? firstName,
    String? middleName,
    String? lastName,
    String? status,
    String? emailVerifiedAt,
  }) async {
    try {
      await _remote.update(
        id,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        status: status,
        emailVerifiedAt: emailVerifiedAt,
      );
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _remote.delete(id);
    } on Object catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
