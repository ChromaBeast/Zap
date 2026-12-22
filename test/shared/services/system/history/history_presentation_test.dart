import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

void main() {
  TransferHistoryTableData entry({
    required String status,
  }) {
    return TransferHistoryTableData(
      id: 'transfer-1',
      fileName: 'file.txt',
      fileSize: 1024,
      userOrDeviceName: 'Peer',
      isSender: true,
      timestamp: DateTime(2026, 4, 5, 12),
      status: status,
      filePath: 'C:/tmp/file.txt',
    );
  }

  test('historyStatusPresentationForEntry normalizes cancelled status', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'failed'),
      metadata: const TransferHistoryMetadata(
        historyId: 'history-1',
        status: 'cancelled',
      ),
    );

    expect(presentation.label, 'Cancelled');
  });

  test('historyStatusPresentationForEntry normalizes timed out status', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'failed'),
      metadata: const TransferHistoryMetadata(
        historyId: 'history-1',
        status: 'Connection timed out',
      ),
    );

    expect(presentation.label, 'Timed out');
  });

  test('historyStatusPresentationForEntry keeps completed status', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'completed'),
    );

    expect(presentation.label, 'Completed');
  });

  test('skipped shows a neutral Skipped label, not Failed', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'skipped'),
    );

    expect(presentation.label, 'Skipped');
    expect(presentation.icon, LucideIcons.skip_forward);
    expect(presentation.color, isNot(AppTokens.signalRose));
  });

  test('legacy capitalised statuses still map to their outcome', () {
    expect(historyStatusPresentationForStatus('Completed').label, 'Completed');
    expect(historyStatusPresentationForStatus('timeout').label, 'Timed out');
    expect(historyStatusPresentationForStatus('Rejected').label, 'Rejected');
    expect(historyStatusPresentationForStatus('Cancelled').label, 'Cancelled');
  });

  test('unknown metadata status falls back to the row status', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'skipped'),
      metadata: const TransferHistoryMetadata(
        historyId: 'history-1',
        status: 'Sending…',
      ),
    );

    expect(presentation.label, 'Skipped');
  });

  test('unrecognised statuses keep the Failed presentation', () {
    expect(historyStatusPresentationForStatus('weird').label, 'Failed');
  });

  test('historyEntryIsTerminal recognises every outcome', () {
    for (final status in [
      'completed',
      'skipped',
      'failed',
      'cancelled',
      'timedout',
      'Rejected',
    ]) {
      expect(historyEntryIsTerminal(entry(status: status)), isTrue,
          reason: status);
    }
    expect(historyEntryIsTerminal(entry(status: 'pending')), isFalse);
  });
}
