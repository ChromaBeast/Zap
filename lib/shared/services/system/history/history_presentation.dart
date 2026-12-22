import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class HistoryStatusPresentation {
  const HistoryStatusPresentation({
    required this.label,
    required this.color,
    required this.icon,
    this.isProblem = true,
  });

  final String label;
  final Color color;
  final IconData icon;

  /// True when the transfer did not succeed. History rows show a status pill
  /// only for these; a completed or skipped row needs no label.
  final bool isProblem;
}

/// The outcome of a history row; metadata (when present) is more specific
/// than the stored row status.
TransferOutcome? historyOutcomeForEntry(
  TransferHistoryTableData item, {
  TransferHistoryMetadata? metadata,
}) {
  final metadataStatus = metadata?.status;
  if (metadataStatus != null && metadataStatus.trim().isNotEmpty) {
    final fromMetadata = parseTransferOutcome(metadataStatus);
    if (fromMetadata != null) return fromMetadata;
  }
  return parseTransferOutcome(item.status);
}

HistoryStatusPresentation historyStatusPresentationForEntry(
  TransferHistoryTableData item, {
  TransferHistoryMetadata? metadata,
}) {
  return historyStatusPresentationForOutcome(
    historyOutcomeForEntry(item, metadata: metadata),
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
  return historyStatusPresentationForOutcome(parseTransferOutcome(status));
}

/// Unknown outcomes keep the historical "Failed" presentation.
HistoryStatusPresentation historyStatusPresentationForOutcome(
  TransferOutcome? outcome,
) {
  return switch (outcome) {
    TransferOutcome.completed => HistoryStatusPresentation(
        label: AppCopy.text('uiec88aab2'),
        color: Colors.green,
        icon: LucideIcons.circle_check,
        isProblem: false,
      ),
    TransferOutcome.skipped => HistoryStatusPresentation(
        label: AppCopy.text('ui32d7a557'),
        color: Colors.blueGrey,
        icon: LucideIcons.skip_forward,
        isProblem: false,
      ),
    TransferOutcome.cancelled => HistoryStatusPresentation(
        label: AppCopy.text('uia62b09bc'),
        color: Colors.orange,
        icon: LucideIcons.ban,
      ),
    TransferOutcome.timedOut => HistoryStatusPresentation(
        label: AppCopy.text('uif7eb6dc4'),
        color: AppTokens.signalRose,
        icon: LucideIcons.clock,
      ),
    TransferOutcome.rejected => HistoryStatusPresentation(
        label: AppCopy.text('uif050c067'),
        color: AppTokens.signalRose,
        icon: LucideIcons.circle_minus,
      ),
    TransferOutcome.failed || null => HistoryStatusPresentation(
        label: AppCopy.text('ui5579c3d4'),
        color: AppTokens.signalRose,
        icon: LucideIcons.circle_exclamation_point,
      ),
  };
}

bool historyEntryIsTerminal(TransferHistoryTableData item,
    {TransferHistoryMetadata? metadata}) {
  return historyOutcomeForEntry(item, metadata: metadata) != null;
}
