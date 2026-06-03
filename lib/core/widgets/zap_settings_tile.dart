import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';

/// Settings row for grouped lists.
class ZapSettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  const ZapSettingsTile({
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
    final color = destructive ? ZapTokens.signalRose : ZapTokens.signalBlue;
    return ZapListTile(
      leading: Icon(icon, color: color),
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
      titleColor: destructive ? ZapTokens.textFor(context) : null,
    );
  }
}
