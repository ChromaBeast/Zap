import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final (color, fallbackIcon, fallbackLabel) = switch (status) {
      AppStatus.success => (
          AppTokens.signalGreen,
          LucideIcons.circle_check,
          'Completed'
        ),
      AppStatus.warning => (
          AppTokens.signalAmber,
          LucideIcons.circle_alert,
          'Partial'
        ),
      AppStatus.error => (
          AppTokens.signalRose,
          LucideIcons.triangle_alert,
          'Failed'
        ),
      AppStatus.pending => (AppTokens.signalBlue, LucideIcons.clock, 'Pending'),
    };

    final text = label ?? fallbackLabel;
    return Semantics(
      label: text,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space8,
          vertical: AppTokens.space4,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          boxShadow: AppTokens.glow(color, 12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? fallbackIcon, size: 12, color: color),
            const SizedBox(width: AppTokens.space4),
            Text(
              text,
              style: AppTokens.label.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
