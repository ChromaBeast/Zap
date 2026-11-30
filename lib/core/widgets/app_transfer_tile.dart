import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_file_thumb.dart';
import 'package:zap/core/widgets/app_status_chip.dart';

enum AppTransferDirection { sent, received }

/// Transfer history row.
///
/// Props: `fileName`, `sizeLabel`, `peerName`, `timestamp`, `status`,
/// `direction`, and `onTap`.
///
/// Example:
/// ```dart
/// AppTransferTile(fileName: 'photo.jpg', peerName: 'Riya')
/// ```
class AppTransferTile extends StatelessWidget {
  final String fileName;
  final String? sizeLabel;
  final String? peerName;
  final DateTime? timestamp;
  final AppStatus status;
  final String? statusLabel;
  final AppTransferDirection direction;
  final VoidCallback? onTap;

  const AppTransferTile({
    super.key,
    required this.fileName,
    this.sizeLabel,
    this.peerName,
    this.timestamp,
    this.status = AppStatus.success,
    this.statusLabel,
    this.direction = AppTransferDirection.sent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space8,
        ),
        child: Row(
          children: [
            AppFileThumb(fileName: fileName),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Row(
                    children: [
                      Icon(
                        direction == AppTransferDirection.sent
                            ? LucideIcons.arrow_up_right
                            : LucideIcons.arrow_down_left,
                        size: 13,
                        color: AppTokens.mutedTextFor(context),
                      ),
                      const SizedBox(width: AppTokens.space4),
                      Expanded(
                        child: Text(
                          [
                            if (peerName != null) peerName,
                            if (sizeLabel != null) sizeLabel,
                            if (timestamp != null) _timeLabel(timestamp!),
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTokens.bodyMd.copyWith(
                            color: AppTokens.mutedTextFor(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            AppStatusChip(status: status, label: statusLabel),
          ],
        ),
      ),
    );
  }

  String _timeLabel(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${time.day}/${time.month}/${time.year}';
  }
}
