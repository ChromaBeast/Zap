import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_file_thumb.dart';
import 'package:zap/core/widgets/zap_status_chip.dart';

enum ZapTransferDirection { sent, received }

/// Transfer history row.
///
/// Props: `fileName`, `sizeLabel`, `peerName`, `timestamp`, `status`,
/// `direction`, and `onTap`.
///
/// Example:
/// ```dart
/// ZapTransferTile(fileName: 'photo.jpg', peerName: 'Riya')
/// ```
class ZapTransferTile extends StatelessWidget {
  final String fileName;
  final String? sizeLabel;
  final String? peerName;
  final DateTime? timestamp;
  final ZapStatus status;
  final String? statusLabel;
  final ZapTransferDirection direction;
  final VoidCallback? onTap;

  const ZapTransferTile({
    super.key,
    required this.fileName,
    this.sizeLabel,
    this.peerName,
    this.timestamp,
    this.status = ZapStatus.success,
    this.statusLabel,
    this.direction = ZapTransferDirection.sent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ZapTokens.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ZapTokens.space16,
          vertical: ZapTokens.space8,
        ),
        child: Row(
          children: [
            ZapFileThumb(fileName: fileName),
            const SizedBox(width: ZapTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: ZapTokens.space4),
                  Row(
                    children: [
                      Icon(
                        direction == ZapTransferDirection.sent
                            ? LucideIcons.arrow_up_right
                            : LucideIcons.arrow_down_left,
                        size: 13,
                        color: ZapTokens.mutedTextFor(context),
                      ),
                      const SizedBox(width: ZapTokens.space4),
                      Expanded(
                        child: Text(
                          [
                            if (peerName != null) peerName,
                            if (sizeLabel != null) sizeLabel,
                            if (timestamp != null) _timeLabel(timestamp!),
                          ].join(' - '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ZapTokens.bodyMd.copyWith(
                            color: ZapTokens.mutedTextFor(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space8),
            ZapStatusChip(status: status, label: statusLabel),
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
