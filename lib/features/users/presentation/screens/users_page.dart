import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/errors/api_exception.dart';

import '../../../access_control/presentation/providers/access_control_providers.dart';
import '../../domain/entities/managed_user.dart';
import '../providers/users_providers.dart';
import '../widgets/user_status_chip.dart';

class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(usersProvider.future),
      child: users.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error.toString(), textAlign: TextAlign.center),
            ),
          ],
        ),
        data: (items) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(
                    item.firstName.isEmpty
                        ? '?'
                        : item.firstName[0].toUpperCase(),
                  ),
                ),
                title: Text(item.fullName),
                subtitle: Text(
                  '${item.email} · ${item.status}'
                  '${item.roles.isEmpty ? '' : ' · ${item.roles.join(', ')}'}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    UserStatusChip(status: item.status),
                    PopupMenuButton<String>(
                      onSelected: (action) =>
                          _perform(context, ref, item, action),
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: 'activate',
                          child: Text('Activate'),
                        ),
                      ],
                    ),
                    const PopupMenuItem(
                      value: 'suspend',
                      child: Text('Suspend'),
                    ),
                    const PopupMenuItem(
                      value: 'roles',
                      child: Text('Assign roles'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Disable account'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _perform(
    BuildContext context,
    WidgetRef ref,
    ManagedUser user,
    String action,
  ) async {
    try {
      final repository = ref.read(userRepositoryProvider);
      if (action == 'activate' || action == 'suspend') {
        await repository.update(
          user.id,
          status: action == 'activate' ? 'active' : 'suspended',
        );
      } else if (action == 'delete') {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Disable account?'),
            content: Text('Disable ${user.email}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Disable'),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        await repository.delete(user.id);
      } else if (action == 'roles') {
        final roles = await ref.read(rolesProvider.future);
        if (!context.mounted) return;
        final selected = Set<String>.from(user.roles);
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setState) => AlertDialog(
              title: const Text('Assign roles'),
              content: SizedBox(
                width: 360,
                child: ListView(
                  shrinkWrap: true,
                  children: roles
                      .map(
                        (role) => CheckboxListTile(
                          title: Text(role.name),
                          value: selected.contains(role.name),
                          onChanged: (checked) => setState(() {
                            checked == true
                                ? selected.add(role.name)
                                : selected.remove(role.name);
                          }),
                        ),
                      )
                      .toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        );
        if (confirmed != true) return;
        await ref
            .read(accessControlRepositoryProvider)
            .assignRoles(user.id, selected.toList());
      }
      ref.invalidate(usersProvider);
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }
}
