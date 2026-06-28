import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_list_tile.dart';

/// Settings row for grouped lists.
class AppSettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  const AppSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppTokens.signalRose : AppTokens.signalBlue;
    return AppListTile(
      leading: Icon(icon, color: color),
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
      titleColor: destructive ? AppTokens.textFor(context) : null,
    );
  }
}
