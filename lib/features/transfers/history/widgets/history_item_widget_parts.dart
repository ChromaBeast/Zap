import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:unishare_app/shared/database/database.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/shared/utils/file_size_formatter.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';

class HistoryDirectionIcon extends StatelessWidget {
  const HistoryDirectionIcon({
    super.key,
    required this.item,
    required this.iconBg,
  });

  final TransferHistoryTableData item;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: item.isSender ? iconBg : Colors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        item.isSender ? Icons.arrow_upward : Icons.arrow_downward,
        color: item.isSender ? AppTheme.primaryColor : Colors.green,
        size: 20,
      ),
    );
  }
}

class HistoryItemText extends StatelessWidget {
  const HistoryItemText({
    super.key,
    required this.item,
    required this.subtitleColor,
  });

  final TransferHistoryTableData item;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    final directionLabel = item.isSender ? 'Sent' : 'Received';
    final metadata = Get.find<HistoryController>().metadataFor(item);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.fileName,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            directionLabel,
            style: const TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.userOrDeviceName,
          style: TextStyle(color: subtitleColor, fontSize: 12),
          overflow: TextOverflow.ellipsis,
        ),
        if (metadata != null) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _HistoryBadge(
                label: metadata.routeLabel,
              ),
              _HistoryBadge(
                label: metadata.encrypted ? 'Encrypted' : 'Open',
              ),
              if (metadata.verificationState ==
                  TransferVerificationState.verified)
                const _HistoryBadge(label: 'Verified'),
            ],
          ),
        ],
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
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          DateFormat('MMM d, j.m').format(item.timestamp),
          style: TextStyle(color: subtitleColor, fontSize: 12),
          textAlign: TextAlign.end,
        ),
        const SizedBox(height: 2),
        Text(
          FileSizeFormatter.format(item.fileSize),
          style: TextStyle(color: subtitleColor, fontSize: 11.5),
        ),
      ],
    );
  }
}

class _HistoryBadge extends StatelessWidget {
  const _HistoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.primaryColor,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
