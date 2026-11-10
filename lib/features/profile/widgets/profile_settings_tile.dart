import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_list_tile.dart';
import 'package:zap/core/widgets/app_settings_tile.dart';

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
    return AppListTile(
      leading: AppSettingsIconTile(icon: icon, destructive: destructive),
      title: title,
      titleColor: destructive
          ? AppTokens.dangerFor(context)
          : AppTokens.textFor(context),
      trailing: trailing ?? const AppSettingsChevron(),
      onTap: onTap,
    );
  }
}
