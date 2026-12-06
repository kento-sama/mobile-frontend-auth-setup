import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app_modules.dart';
import '../../../../core/presentation/responsive_layout.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).value;
    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = session.user;
    final modules = appModules
        .where((feature) => user.can(feature.listPermission))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Account',
            onPressed: () => context.push('/account'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ResponsiveLayout(
        mobileBuilder: (_) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _welcome(context, user.fullName, user.email),
            const SizedBox(height: 20),
            ...modules.map((feature) => _moduleCard(context, feature)),
            if (modules.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('No modules are available for this account.'),
              ),
          ],
        ),
        wideBuilder: (_) => ListView(
          padding: const EdgeInsets.all(32),
          children: [
            _welcome(context, user.fullName, user.email),
            const SizedBox(height: 24),
            GridView.extent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 110,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: modules
                  .map((feature) => _moduleCard(context, feature))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome(BuildContext context, String name, String email) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, $name',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(email),
        ],
      ),
    ),
  );

  Widget _moduleCard(BuildContext context, dynamic feature) => Card(
    child: ListTile(
      leading: Icon(feature.icon),
      title: Text(feature.title),
      subtitle: Text(feature.listPermission),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go(feature.path),
    ),
  );
}
