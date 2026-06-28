import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';



class HistoryItemText extends StatelessWidget {
  const HistoryItemText({
    super.key,
    required this.item,
  });

  final TransferHistoryTableData item;

  @override
  Widget build(BuildContext context) {
    final peerName = item.userOrDeviceName.trim();
    final direction = item.isSender ? 'Sent' : 'Received';
    final peerPart = peerName.isNotEmpty
        ? (item.isSender ? 'Sent to $peerName' : 'Received from $peerName')
        : direction;
    final sizeLabel = FileSizeFormatter.format(item.fileSize);
    
    final rawStatus = item.status.toLowerCase();
    final statusText = (rawStatus == 'completed' || rawStatus == 'success')
        ? 'Success'
        : (rawStatus == 'failed' ? 'Failed' : (rawStatus == 'cancelled' ? 'Cancelled' : item.status));

    final subtitle = '$peerPart  •  $sizeLabel  •  $statusText';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.fileName,
          style: AppTokens.bodyLg.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
            fontSize: 12,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }
}

class HistoryItemMeta extends StatelessWidget {
  const HistoryItemMeta({
    super.key,
    required this.item,
    required this.statusColor,
    required this.statusText,
  });

  final TransferHistoryTableData item;
  final Color statusColor;
  final String statusText;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
