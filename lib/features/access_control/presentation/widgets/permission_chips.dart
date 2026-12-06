import 'package:material_ui/material_ui.dart';

class PermissionChips extends StatelessWidget {
  const PermissionChips({required this.permissions, super.key});

  final List<String> permissions;

  @override
  Widget build(BuildContext context) {
    if (permissions.isEmpty) return const Text('No permissions');
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: permissions
          .map((permission) => Chip(label: Text(permission)))
          .toList(),
    );
  }
}
