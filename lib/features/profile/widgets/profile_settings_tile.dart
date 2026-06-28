import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_list_tile.dart';

class ProfileSettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  const ProfileSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = destructive
        ? AppTokens.signalRose
        : AppTokens.textFor(context).withValues(alpha: 0.7);

    final titleColor = destructive
        ? AppTokens.signalRose
        : AppTokens.textFor(context);

    return AppListTile(
      leading: Icon(
        icon,
        color: iconColor,
        size: 22,
      ),
      title: title,
      titleColor: titleColor,
      trailing: trailing ??
          Icon(
            Icons.chevron_right_rounded,
            color: AppTokens.mutedTextFor(context).withValues(alpha: 0.4),
            size: 22,
          ),
      onTap: onTap,
    );
  }
}
