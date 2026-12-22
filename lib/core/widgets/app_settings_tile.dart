import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_list_tile.dart';
import 'package:zap/core/widgets/app_toggle.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_directional_icons.dart';

/// Settings row for grouped lists: 40px icon tile, 15/600 title, 13 muted
/// subtitle and a trailing control (a chevron when tappable by default).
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

  /// A row whose trailing control is an [AppToggle]; the whole row toggles.
  AppSettingsTile.toggle({
    Key? key,
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) : this(
          key: key,
          icon: icon,
          title: title,
          subtitle: subtitle,
          trailing: AppToggle(
            value: value,
            onChanged: onChanged,
            semanticLabel: title,
          ),
          onTap: () => onChanged(!value),
        );

  @override
  Widget build(BuildContext context) {
    return AppListTile(
      leading: AppSettingsIconTile(icon: icon, destructive: destructive),
      title: title,
      subtitle: subtitle,
      trailing: trailing ?? (onTap != null ? const AppSettingsChevron() : null),
      onTap: onTap,
      titleColor: destructive ? AppTokens.dangerFor(context) : null,
    );
  }
}

/// 40px rounded icon tile used as the leading slot of settings rows.
class AppSettingsIconTile extends StatelessWidget {
  final IconData icon;
  final bool destructive;
  final Color? color;

  const AppSettingsIconTile({
    super.key,
    required this.icon,
    this.destructive = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tint = color ??
        (destructive
            ? AppTokens.dangerFor(context)
            : AppTokens.textFor(context));
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: destructive
            ? tint.withValues(alpha: 0.12)
            : AppTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Icon(icon, size: 20, color: tint),
    );
  }
}

/// Muted trailing chevron for navigational settings rows.
class AppSettingsChevron extends StatelessWidget {
  const AppSettingsChevron({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      AppDirectionalIcons.chevronRight,
      size: 20,
      color: AppTokens.mutedTextFor(context),
    );
  }
}
