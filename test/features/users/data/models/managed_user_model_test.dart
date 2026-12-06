import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/users/data/models/managed_user_model.dart';

void main() {
  test('maps a managed user and string roles', () {
    final user = ManagedUserModel.fromJson({
      'id': 42,
      'first_name': 'Ada',
      'middle_name': null,
      'last_name': 'Lovelace',
      'email': 'ada@example.com',
      'status': 'active',
      'roles': ['access-manager', 'member'],
    });

    expect(user.id, 42);
    expect(user.fullName, 'Ada Lovelace');
    expect(user.roles, ['access-manager', 'member']);
  });

  test('maps role objects returned by the API', () {
    final user = ManagedUserModel.fromJson({
      'id': 42,
      'first_name': 'Ada',
      'middle_name': null,
      'last_name': 'Lovelace',
      'email': 'ada@example.com',
      'status': 'active',
      'roles': [
        {'name': 'access-manager'},
        {'name': 'member'},
      ],
    });

    expect(user.roles, ['access-manager', 'member']);
  });

  test('defaults missing roles to an empty list', () {
    final user = ManagedUserModel.fromJson({
      'id': 42,
      'first_name': 'Ada',
      'middle_name': null,
      'last_name': 'Lovelace',
      'email': 'ada@example.com',
      'status': 'active',
    });

    expect(user.roles, isEmpty);
  });

  test('rejects a missing required field', () {
    expect(
      () => ManagedUserModel.fromJson({
        'id': 42,
        'email': 'ada@example.com',
        'status': 'active',
      }),
      throwsFormatException,
    );
  });
}
