import 'package:flutter/material.dart';
import 'package:unishare_app/core/theme/app_theme.dart';

class SettingsTile extends StatelessWidget {
  final IconData? icon;
  final Widget? leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const SettingsTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  }) : assert(icon != null || leading != null,
            'Either icon or leading must be provided.');

  @override
  Widget build(BuildContext context) {
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.1);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.55);
    final leadingIcon = leading ?? Icon(icon, color: AppTheme.primaryColor);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        minVerticalPadding: 14,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: leadingIcon,
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w700, color: textColor),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: subtitleColor, fontSize: 12, height: 1.35),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: subtitleColor),
      ),
    );
  }
}
