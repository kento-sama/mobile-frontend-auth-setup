import 'package:material_ui/material_ui.dart';

import 'core/presentation/app_feature.dart';
import 'features/users/presentation/screens/users_page.dart';
import 'features/access_control/presentation/screens/access_control_page.dart';

const appModules = <AppFeature>[
  AppFeature(
    title: 'Users',
    path: '/users',
    listPermission: 'users.view',
    icon: Icons.people_outline,
    pageBuilder: _usersPage,
  ),
  AppFeature(
    title: 'Access control',
    path: '/access-control',
    listPermission: 'roles.view',
    icon: Icons.security_outlined,
    pageBuilder: _accessControlPage,
  ),
];

Widget _usersPage(BuildContext context) => const UsersPage();
Widget _accessControlPage(BuildContext context) => const AccessControlPage();
