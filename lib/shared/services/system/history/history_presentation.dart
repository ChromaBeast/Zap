import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

class HistoryStatusPresentation {
  const HistoryStatusPresentation({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

HistoryStatusPresentation historyStatusPresentationForEntry(
  TransferHistoryTableData item, {
  TransferHistoryMetadata? metadata,
}) {
  return historyStatusPresentationForStatus(
    metadata?.status ?? item.status,
  );
}

HistoryStatusPresentation historyStatusPresentationForBatch(
  Iterable<TransferHistoryTableData> items, {
  TransferHistoryMetadata? metadata,
}) {
  String firstStatus = metadata?.status ?? '';
  if (firstStatus.isEmpty) {
    for (final item in items) {
      firstStatus = item.status;
      break;
    }
  }
  return historyStatusPresentationForStatus(firstStatus);
}

HistoryStatusPresentation historyStatusPresentationForStatus(String status) {
  final normalized = status.trim().toLowerCase();
  if (normalized.contains('cancel')) {
    return HistoryStatusPresentation(
      label: AppCopy.text('uia62b09bc'),
      color: Colors.orange,
      icon: Icons.block_rounded,
    );
  }
  if (normalized.contains('timeout') || normalized.contains('timed out')) {
    return HistoryStatusPresentation(
      label: AppCopy.text('uif7eb6dc4'),
      color: AppTheme.errorColor,
      icon: Icons.schedule_rounded,
    );
  }
  if (normalized.startsWith('completed') ||
      normalized == 'done' ||
      normalized.contains('saved')) {
    return HistoryStatusPresentation(
      label: AppCopy.text('uiec88aab2'),
      color: Colors.green,
      icon: Icons.check_circle_rounded,
    );
  }
  return HistoryStatusPresentation(
    label: AppCopy.text('ui5579c3d4'),
    color: AppTheme.errorColor,
    icon: Icons.error_rounded,
  );
}

bool historyEntryIsTerminal(TransferHistoryTableData item,
    {TransferHistoryMetadata? metadata}) {
  final status = metadata?.status ?? item.status;
  final normalized = status.trim().toLowerCase();
  return normalized.startsWith('completed') ||
      normalized == 'done' ||
      normalized.contains('saved') ||
      normalized.contains('cancel') ||
      normalized.startsWith('failed') ||
      normalized.startsWith('rejected') ||
      normalized.startsWith('no response') ||
      normalized.startsWith('rate limited') ||
      normalized.contains('timed out');
}
