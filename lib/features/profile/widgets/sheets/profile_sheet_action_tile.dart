import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/widgets/widgets.dart';

class ProfileSheetActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const ProfileSheetActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.58);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: 16,
      child: AppListTile(
        onTap: onTap,
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: title,
        subtitle: subtitle,
        trailing:
            trailing ?? Icon(Icons.chevron_right_rounded, color: subtitleColor),
      ),
    );
  }
}
