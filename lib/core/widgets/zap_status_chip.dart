import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';

enum ZapStatus { success, warning, error, pending }

/// Small semantic status pill.
class ZapStatusChip extends StatelessWidget {
  final ZapStatus status;
  final String? label;
  final IconData? icon;

  const ZapStatusChip({
    super.key,
    required this.status,
    this.label,
    this.icon,
  });

  factory ZapStatusChip.fromText(String status, {Key? key, String? label}) {
    final normalized = status.toLowerCase();
    final resolved = normalized.contains('fail') ||
            normalized.contains('error') ||
            normalized.contains('cancel')
        ? ZapStatus.error
        : normalized.contains('partial') || normalized.contains('warning')
            ? ZapStatus.warning
            : normalized.contains('pending') || normalized.contains('progress')
                ? ZapStatus.pending
                : ZapStatus.success;
    return ZapStatusChip(key: key, status: resolved, label: label);
  }

  @override
  Widget build(BuildContext context) {
    final (color, fallbackIcon, fallbackLabel) = switch (status) {
      ZapStatus.success => (
          ZapTokens.signalGreen,
          LucideIcons.circle_check,
          'Completed'
        ),
      ZapStatus.warning => (
          ZapTokens.signalAmber,
          LucideIcons.circle_alert,
          'Partial'
        ),
      ZapStatus.error => (
          ZapTokens.signalRose,
          LucideIcons.triangle_alert,
          'Failed'
        ),
      ZapStatus.pending => (ZapTokens.signalBlue, LucideIcons.clock, 'Pending'),
    };

    final text = label ?? fallbackLabel;
    return Semantics(
      label: text,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: ZapTokens.space8,
          vertical: ZapTokens.space4,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(ZapTokens.rFull),
          boxShadow: ZapTokens.glow(color, 12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? fallbackIcon, size: 12, color: color),
            const SizedBox(width: ZapTokens.space4),
            Text(
              text,
              style: ZapTokens.label.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
