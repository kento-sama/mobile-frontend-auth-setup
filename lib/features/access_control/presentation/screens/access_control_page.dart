import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/errors/api_exception.dart';

import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/access_entities.dart';
import '../providers/access_control_providers.dart';
import '../widgets/permission_chips.dart';

class AccessControlPage extends ConsumerStatefulWidget {
  const AccessControlPage({this.user, super.key});

  final User? user;

  @override
  ConsumerState<AccessControlPage> createState() => _AccessControlPageState();
}

class _AccessControlPageState extends ConsumerState<AccessControlPage> {
  int _tab = 0;
  User get _user =>
      widget.user ?? ref.watch(authControllerProvider).value!.user;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: _tab,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          bottom: TabBar(
            onTap: (value) => setState(() => _tab = value),
            tabs: const [
              Tab(text: 'Roles'),
              Tab(text: 'Permissions'),
            ],
          ),
        ),
        body: TabBarView(children: [_roles(), _permissions()]),
        floatingActionButton:
            (_tab == 0 && _user.can('roles.manage')) ||
                (_tab == 1 && _user.can('permissions.manage'))
            ? FloatingActionButton(
                tooltip: _tab == 0 ? 'Create role' : 'Create permission',
                onPressed: () => _tab == 0 ? _editRole() : _editPermission(),
                child: const Icon(Icons.add),
              )
            : null,
      ),
    );
  }

  Widget _roles() {
    final roles = ref.watch(rolesProvider);
    return roles.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(error.toString())),
      data: (items) => ListView(
        padding: const EdgeInsets.all(12),
        children: items
            .map(
              (role) => Card(
                child: ListTile(
                  title: Text(role.name),
                  subtitle: PermissionChips(permissions: role.permissions),
                  trailing: _user.can('roles.manage')
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit role',
                              onPressed: () => _editRole(role),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete role',
                              onPressed: () => _deleteRole(role),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _permissions() {
    final permissions = ref.watch(permissionsProvider);
    return permissions.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(error.toString())),
      data: (items) => ListView(
        padding: const EdgeInsets.all(12),
        children: items
            .map(
              (permission) => Card(
                child: ListTile(
                  title: Text(permission.name),
                  trailing: _user.can('permissions.manage')
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit permission',
                              onPressed: () => _editPermission(permission),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete permission',
                              onPressed: () => _deletePermission(permission),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _editRole([AccessRole? role]) async {
    try {
      final available = await ref.read(permissionsProvider.future);
      if (!mounted) return;
      final name = TextEditingController(text: role?.name);
      final selected = Set<String>.from(role?.permissions ?? const <String>[]);
      final saved = await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(role == null ? 'Create role' : 'Edit role'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Role name'),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: available
                          .map(
                            (permission) => CheckboxListTile(
                              title: Text(permission.name),
                              value: selected.contains(permission.name),
                              onChanged: (checked) => setState(() {
                                checked == true
                                    ? selected.add(permission.name)
                                    : selected.remove(permission.name);
                              }),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: name.text.trim().isEmpty
                    ? null
                    : () => Navigator.pop(context, true),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );
      if (saved == true) {
        final repository = ref.read(accessControlRepositoryProvider);
        role == null
            ? await repository.createRole(name.text.trim(), selected.toList())
            : await repository.updateRole(
                role.id,
                name.text.trim(),
                selected.toList(),
              );
        ref.invalidate(rolesProvider);
      }
      name.dispose();
    } on ApiException catch (error) {
      _showError(error);
    }
  }

  Future<void> _editPermission([AccessPermission? permission]) async {
    final name = TextEditingController(text: permission?.name);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          permission == null ? 'Create permission' : 'Edit permission',
        ),
        content: TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Permission name'),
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
    );
    try {
      if (saved == true && name.text.trim().isNotEmpty) {
        final repository = ref.read(accessControlRepositoryProvider);
        permission == null
            ? await repository.createPermission(name.text.trim())
            : await repository.updatePermission(
                permission.id,
                name.text.trim(),
              );
        ref.invalidate(permissionsProvider);
      }
    } on ApiException catch (error) {
      _showError(error);
    }
    name.dispose();
  }

  Future<void> _deleteRole(AccessRole role) async {
    final confirmed = await _confirmDelete('role', role.name);
    if (!mounted || !confirmed) return;
    try {
      await ref.read(accessControlRepositoryProvider).deleteRole(role.id);
      ref.invalidate(rolesProvider);
    } on ApiException catch (error) {
      _showError(error);
    }
  }

  Future<void> _deletePermission(AccessPermission permission) async {
    final confirmed = await _confirmDelete('permission', permission.name);
    if (!mounted || !confirmed) return;
    try {
      await ref
          .read(accessControlRepositoryProvider)
          .deletePermission(permission.id);
      ref.invalidate(permissionsProvider);
    } on ApiException catch (error) {
      _showError(error);
    }
  }

  Future<bool> _confirmDelete(String type, String name) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Delete $type?'),
          content: Text('Delete "$name"? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  void _showError(ApiException error) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}
