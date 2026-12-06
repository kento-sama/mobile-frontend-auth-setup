import 'package:material_ui/material_ui.dart';

class AppFeature {
  const AppFeature({
    required this.title,
    required this.path,
    required this.listPermission,
    required this.icon,
    required this.pageBuilder,
  });

  final String title;
  final String path;
  final String listPermission;
  final IconData icon;
  final WidgetBuilder pageBuilder;
}
