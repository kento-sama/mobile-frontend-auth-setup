import 'package:material_ui/material_ui.dart';

class UserStatusChip extends StatelessWidget {
  const UserStatusChip({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final active = status == 'active';
    return Chip(
      label: Text(status),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      side: BorderSide(
        color: active
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline,
      ),
    );
  }
}
