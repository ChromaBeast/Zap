import 'package:material_ui/material_ui.dart';

/// One step of the Setup checklist: a check ([complete]) and its fix.
class SetupItem {
  final String title;

  /// One line on why the step matters, shown while it is still to do.
  final String subtitle;
  final bool complete;
  final IconData icon;
  final Future<void> Function() action;

  const SetupItem({
    required this.title,
    required this.subtitle,
    required this.complete,
    required this.icon,
    required this.action,
  });
}
