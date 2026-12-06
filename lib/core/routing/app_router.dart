import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_modules.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/account_page.dart';
import '../../features/auth/presentation/screens/login_page.dart';
import '../../features/dashboard/presentation/screens/dashboard_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final path = state.matchedLocation;
      final isAuthPage = path == '/login' || path == '/signup';
      if (auth.isLoading) return null;
      if (auth.value == null) return isAuthPage ? null : '/login';
      if (isAuthPage) return '/dashboard';
      final user = auth.value!.user;
      final feature = appModules
          .where(
            (item) => path == item.path || path.startsWith('${item.path}/'),
          )
          .firstOrNull;
      if (feature != null && !user.can(feature.listPermission)) {
        return '/forbidden';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/signup', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/dashboard', builder: (_, _) => const DashboardPage()),
      GoRoute(path: '/account', builder: (_, _) => const AccountPage()),
      for (final feature in appModules)
        GoRoute(
          path: feature.path,
          builder: (context, _) => feature.pageBuilder(context),
        ),
      GoRoute(
        path: '/forbidden',
        builder: (_, _) =>
            const Scaffold(body: Center(child: Text('Access denied'))),
      ),
    ],
  );
  ref.listen(authControllerProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});
