import '../entities/managed_user.dart';
import '../repositories/user_repository.dart';

class ListUsers {
  const ListUsers(this.repository);
  final UserRepository repository;

  Future<List<ManagedUser>> call() => repository.list();
}

class GetUser {
  const GetUser(this.repository);
  final UserRepository repository;
  Future<ManagedUser> call(int id) => repository.get(id);
}

class UpdateUser {
  const UpdateUser(this.repository);
  final UserRepository repository;
  Future<void> call(
    int id, {
    String? firstName,
    String? middleName,
    String? lastName,
    String? status,
  }) =>
      repository.update(
        id,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        status: status,
      );
}
