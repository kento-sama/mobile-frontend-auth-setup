import '../../domain/entities/managed_user.dart';

class ManagedUserModel extends ManagedUser {
  const ManagedUserModel({
    required super.id,
    required super.firstName,
    required super.middleName,
    required super.lastName,
    required super.email,
    required super.status,
    required super.roles,
  });

  factory ManagedUserModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final firstName = json['first_name'];
    final middleName = json['middle_name'];
    final lastName = json['last_name'];
    final email = json['email'];
    final status = json['status'];

    if (id is! int) {
      throw const FormatException('The user API must return an integer id.');
    }
    if (firstName is! String || firstName.isEmpty) {
      throw const FormatException(
        'The user API must return a first_name.',
      );
    }
    if (middleName != null && middleName is! String) {
      throw const FormatException(
        'The user API middle_name must be a string.',
      );
    }
    if (lastName is! String || lastName.isEmpty) {
      throw const FormatException(
        'The user API must return a last_name.',
      );
    }
    if (email is! String || email.isEmpty) {
      throw const FormatException('The user API must return an email.');
    }
    if (status is! String || status.isEmpty) {
      throw const FormatException('The user API must return a status.');
    }

    return ManagedUserModel(
      id: id,
      firstName: firstName,
      middleName: (middleName as String?) ?? '',
      lastName: lastName,
      email: email,
      status: status,
      roles: _roles(json['roles']),
    );
  }

  static List<String> _roles(Object? value) {
    if (value == null) return const [];
    if (value is! List) {
      throw const FormatException('The user API roles field must be a list.');
    }
    return value
        .map((role) {
          if (role is String) return role;
          if (role is Map) return role['name']?.toString() ?? '';
          throw const FormatException(
            'The user API contains an invalid role value.',
          );
        })
        .where((role) => role.isNotEmpty)
        .toList();
  }
}
