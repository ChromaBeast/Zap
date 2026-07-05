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
    final cleanStatus = item.status.toLowerCase();
    final isSuccess = cleanStatus == 'completed' || cleanStatus == 'success';
    final isFailed = cleanStatus == 'failed';
    
    final Color badgeColor = isSuccess 
        ? AppTokens.signalGreen 
        : (isFailed ? AppTokens.signalRose : AppTokens.signalAmber);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: badgeColor.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSuccess 
                ? Icons.check_circle_outline_rounded 
                : (isFailed ? Icons.error_outline_rounded : Icons.cancel_outlined),
            size: 11,
            color: badgeColor,
          ),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: AppTokens.label.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w800,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

