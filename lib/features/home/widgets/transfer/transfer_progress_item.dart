import 'package:flutter/material.dart';
import 'package:unishare_app/core/models/active_transfer.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/utils/transfer_string_utils.dart';
import 'package:unishare_app/core/widgets/surfaces/app_card.dart';

class TransferProgressItem extends StatelessWidget {
  final ActiveTransfer transfer;
  const TransferProgressItem({super.key, required this.transfer});

  @override
  Widget build(BuildContext context) {
    return _content(context);
  }

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final double progress = transfer.progress;
    final String fileName = transfer.fileName;
    final String status = transfer.status;
    final bool isDownload = transfer.isDownload;
    final String? detail = transfer.detail;
    final String? actionLabel = transfer.actionLabel;
    final VoidCallback? action = transfer.action;
    final String? secondaryActionLabel = transfer.secondaryActionLabel;
    final VoidCallback? secondaryAction = transfer.secondaryAction;
    final bool hasDetail = detail != null && detail.trim().isNotEmpty;
    final bool hasAction = actionLabel != null && action != null;
    final bool hasSecondaryAction =
        secondaryActionLabel != null && secondaryAction != null;
    final statusLower = status.toLowerCase();
    final isTerminal = TransferStringUtils.isTerminalStatus(status);
    final showIndeterminate = progress <= 0.0 &&
        !isTerminal &&
        (statusLower.contains('waiting') ||
            statusLower.contains('connecting') ||
            statusLower.contains('preparing') ||
            statusLower.contains('notifying') ||
            statusLower.contains('queued') ||
            statusLower.contains('sending') ||
            statusLower.contains('receiving') ||
            statusLower.contains('resuming'));

    final barColor = isDownload ? AppTheme.accentTeal : AppTheme.primaryColor;
    final secondaryText = scheme.onSurface.withValues(alpha: 0.66);
    final tertiaryText = scheme.onSurface.withValues(alpha: 0.46);
    final subtleSurface =
        scheme.surfaceContainerHighest.withValues(alpha: 0.32);
    final icon =
        isDownload ? Icons.file_download_rounded : Icons.file_upload_rounded;
    final progressPercent = (progress * 100).clamp(0, 100).toInt();
    final progressLabel = progress >= 1.0
        ? 'Done'
        : showIndeterminate
            ? 'Live'
            : '$progressPercent%';
    final directionLabel = isDownload ? 'Receiving' : 'Sending';

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  directionLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: barColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Encrypted',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: tertiaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: subtleSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: barColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  progressLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: barColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: showIndeterminate ? null : progress,
              backgroundColor: subtleSurface,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 6,
            ),
          ),
          if (hasDetail || hasAction || hasSecondaryAction) ...[
            const SizedBox(height: 12),
            if (hasDetail)
              Text(
                detail,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tertiaryText,
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            if (hasAction || hasSecondaryAction) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (hasSecondaryAction)
                    _actionButton(
                      secondaryAction,
                      secondaryActionLabel,
                      isPrimary: false,
                    ),
                  if (hasAction)
                    _actionButton(
                      action,
                      actionLabel,
                      isPrimary: true,
                      accent: barColor,
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _actionButton(
    VoidCallback? onPressed,
    String? label, {
    required bool isPrimary,
    Color? accent,
  }) =>
      TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: isPrimary ? Colors.white : null,
          backgroundColor: isPrimary ? accent : null,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            side: isPrimary || accent == null
                ? BorderSide.none
                : BorderSide(color: accent.withValues(alpha: 0.18)),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(label ?? ''),
      );
}
