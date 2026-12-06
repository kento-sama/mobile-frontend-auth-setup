import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/errors/api_exception.dart';

import '../../domain/entities/auth_session.dart';
import '../providers/auth_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({required this.session, super.key});

  final AuthSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = session.user;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CircleAvatar(
          radius: 36,
          child: Text(
            user.firstName.isEmpty
                ? '?'
                : user.firstName[0].toUpperCase(),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          user.fullName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(user.email, textAlign: TextAlign.center),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Roles'),
            subtitle: Text(user.roles.join(', ')),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.phonelink_lock),
            title: const Text('Two-factor authentication'),
            subtitle: Text(user.twoFactorMethod),
            trailing: Icon(
              user.twoFactorMethod == 'disabled'
                  ? Icons.warning_amber
                  : Icons.verified_user,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (user.twoFactorMethod == 'disabled') ...[
          OutlinedButton.icon(
            onPressed: () => _enable(context, ref, 'email'),
            icon: const Icon(Icons.email_outlined),
            label: const Text('Enable email 2FA'),
          ),
          OutlinedButton.icon(
            onPressed: () => _enable(context, ref, 'authenticator'),
            icon: const Icon(Icons.qr_code),
            label: const Text('Set up authenticator'),
          ),
        ] else
          OutlinedButton.icon(
            onPressed: () => _disable(context, ref),
            icon: const Icon(Icons.lock_open),
            label: const Text('Disable 2FA'),
          ),
      ],
    );
  }

  Future<void> _enable(
    BuildContext context,
    WidgetRef ref,
    String method,
  ) async {
    final password = await _prompt(context, 'Confirm password', obscure: true);
    if (password == null) return;
    try {
      final repository = ref.read(authRepositoryProvider);
      final response = await repository.enableTwoFactor(password, method);
      if (!context.mounted) return;
      if (method == 'authenticator') {
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Add authenticator'),
            content: SelectableText(
              '${response['otpauth_uri']}\n\nSecret: ${response['secret']}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Continue'),
              ),
            ],
          ),
        );
        if (!context.mounted) return;
        final code = await _prompt(context, 'Authenticator code');
        if (code == null) return;
        final confirmed = await repository.confirmAuthenticator(code);
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Save recovery codes'),
            content: SelectableText(
              List<String>.from(confirmed['recovery_codes']).join('\n'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Saved'),
              ),
            ],
          ),
        );
      }
      await ref.read(authControllerProvider.notifier).refreshIdentity();
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final password = await _prompt(context, 'Confirm password', obscure: true);
    if (password == null) return;
    try {
      await ref.read(authRepositoryProvider).disableTwoFactor(password);
      await ref.read(authControllerProvider.notifier).refreshIdentity();
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<String?> _prompt(
    BuildContext context,
    String label, {
    bool obscure = false,
  }) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          obscureText: obscure,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
          onSubmitted: (_) => Navigator.pop(dialogContext, controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    controller.dispose();
    return value?.trim().isEmpty == true ? null : value?.trim();
  }
}
