import 'package:material_ui/material_ui.dart';

class SetupItem {
  final String title;
  final String subtitle;
  final String? completedSubtitle;
  final String? estimatedTime;
  final bool complete;
  final IconData icon;
  final Color color;
  final Future<void> Function() action;
  final String? actionLabel;

  const SetupItem({
    required this.title,
    required this.subtitle,
    this.completedSubtitle,
    this.estimatedTime,
    required this.complete,
    required this.icon,
    required this.color,
    required this.action,
    this.actionLabel,
  });
}
