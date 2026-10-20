import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

void main() {
  test('action changes preserve explicit terminal phases with custom labels',
      () {
    for (final phase in [TransferUiPhase.failed, TransferUiPhase.cancelled]) {
      final transfer = ActiveTransfer(
          id: 'apk',
          fileName: 'large.apk',
          status: 'Connection closed',
          progress: 0.6,
          isDownload: true,
          phase: phase,
          actionLabel: 'Retry',
          action: () {});
      final copy = transfer
          .copyWith(clearActions: true)
          .copyWith(actionLabel: 'Dismiss', action: () {});
      expect(copy.phase, phase);
      expect(copy.progress, 0.6);
    }
  });

  test('a new status still infers a phase unless explicitly supplied', () {
    final transfer = ActiveTransfer(
        id: 'apk',
        fileName: 'large.apk',
        status: 'Waiting',
        progress: 0,
        isDownload: true);
    expect(transfer.copyWith(status: 'Transferring…').phase,
        TransferUiPhase.transferring);
    expect(
        transfer
            .copyWith(
                status: 'Connection closed', phase: TransferUiPhase.failed)
            .phase,
        TransferUiPhase.failed);
  });
}
