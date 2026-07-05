import 'package:flutter/material.dart';

class SetupItem {
  final String title;
  final String subtitle;
  final bool complete;
  final IconData icon;
  final Color color;
  final Future<void> Function() action;

  const SetupItem({
    required this.title,
    required this.subtitle,
    required this.complete,
    required this.icon,
    required this.color,
    required this.action,
  });
}
