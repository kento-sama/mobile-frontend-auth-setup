import '../entities/managed_user.dart';
import '../../../../core/domain/entities/paginated_result.dart';

abstract interface class UserRepository {
  Future<List<ManagedUser>> list();
  Future<PaginatedResult<ManagedUser>> paginated({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
  });
  Future<ManagedUser> get(int id);
  Future<void> update(
    int id, {
    String? firstName,
    String? middleName,
    String? lastName,
    String? status,
    String? emailVerifiedAt,
  });
  Future<void> delete(int id);
}
