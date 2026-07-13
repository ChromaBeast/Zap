import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class SettingsTile extends StatefulWidget {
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
  State<SettingsTile> createState() => _SettingsTileState();
}

class _SettingsTileState extends State<SettingsTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final iconBg = AppTokens.signalBlue.withValues(alpha: 0.10);
    final textColor = AppTokens.textFor(context);
    final subtitleColor = AppTokens.mutedTextFor(context);
    final cardColor =
        AppTokens.cardFor(context).withValues(alpha: isDark ? 0.65 : 0.94);
    final borderColor =
        AppTokens.borderFor(context).withValues(alpha: isDark ? 0.12 : 0.7);

    final leadingIcon = widget.leading ??
        Icon(widget.icon, color: AppTokens.signalBlue);

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: AppTokens.quick,
      curve: AppTokens.ease,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppTokens.space16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(AppTokens.radiusXl),
            border: Border.all(color: borderColor),
            boxShadow: AppTokens.shadowSm,
          ),
          child: ListTile(
            minVerticalPadding: 14,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusXl)),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space20, vertical: AppTokens.space8),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius:
                    BorderRadius.circular(AppTokens.radiusMd),
              ),
              alignment: Alignment.center,
              child: leadingIcon,
            ),
            title: Text(
              widget.title,
              style: AppTokens.titleMd.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              widget.subtitle,
              style: AppTokens.bodyMd.copyWith(
                color: subtitleColor,
                height: 1.35,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: subtitleColor.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}
