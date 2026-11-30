import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

enum AppStatus { success, warning, error, pending }

/// Small semantic status pill.
class AppStatusChip extends StatelessWidget {
  final AppStatus status;
  final String? label;
  final IconData? icon;

  const AppStatusChip({
    super.key,
    required this.status,
    this.label,
    this.icon,
  });

  factory AppStatusChip.fromText(String status, {Key? key, String? label}) {
    final normalized = status.toLowerCase();
    final resolved = normalized.contains('fail') ||
            normalized.contains('error') ||
            normalized.contains('cancel')
        ? AppStatus.error
        : normalized.contains('partial') || normalized.contains('warning')
            ? AppStatus.warning
            : normalized.contains('pending') || normalized.contains('progress')
                ? AppStatus.pending
                : AppStatus.success;
    return AppStatusChip(key: key, status: resolved, label: label);
  }

  /// Text-safe tone colour for [status] (AA on light surfaces).
  static Color colorFor(BuildContext context, AppStatus status) {
    final dark = AppTokens.isDark(context);
    return switch (status) {
      AppStatus.success => AppTokens.successFor(context),
      AppStatus.warning =>
        dark ? AppTokens.signalAmber : AppTokens.warningStrong,
      AppStatus.error => AppTokens.dangerFor(context),
      AppStatus.pending => AppTokens.accentFor(context),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (fallbackIcon, fallbackLabel) = switch (status) {
      AppStatus.success => (LucideIcons.circle_check, 'Completed'),
      AppStatus.warning => (LucideIcons.circle_exclamation_point, 'Partial'),
      AppStatus.error => (LucideIcons.triangle_exclamation_point, 'Failed'),
      AppStatus.pending => (LucideIcons.clock, 'Pending'),
    };
    final color = colorFor(context, status);

    final text = label ?? fallbackLabel;
    return Semantics(
      label: text,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color:
              color.withValues(alpha: AppTokens.isDark(context) ? 0.18 : 0.12),
          borderRadius: BorderRadius.circular(AppTokens.rFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon ?? fallbackIcon, size: 12, color: color)
            else
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontFamily: AppTokens.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.4,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
