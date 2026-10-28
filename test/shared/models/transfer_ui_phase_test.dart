import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

void main() {
  test('ended statuses are terminal wherever the keyword appears', () {
    const failed = [
      'Failed (request)',
      'Transfer failed',
      'LAN transfer failed',
      'Nearby native transfer failed',
      'No response',
      'Request unavailable',
      'Transfer unavailable',
      'Request expired or rejected',
      'Rejected',
      'Could not read file',
      'Recipient could not save the file',
      'Unreadable file',
      'Connection timed out',
      'Rate limited',
    ];
    for (final status in failed) {
      expect(inferTransferUiPhase(status), TransferUiPhase.failed,
          reason: status);
      expect(TransferStringUtils.isTerminalStatus(status), isTrue,
          reason: status);
    }
    expect(inferTransferUiPhase('Transfer cancelled'),
        TransferUiPhase.cancelled);
    expect(inferTransferUiPhase('Skipped by receiver'),
        TransferUiPhase.completed);
    expect(inferTransferUiPhase('Saved to Downloads'),
        TransferUiPhase.completed);
  });

  test('live statuses stay non-terminal', () {
    const live = [
      'Cancelling…',
      'Cancel failed',
      'Waiting for acceptance…',
      'Sending…',
      'Retrying…',
      'Finalizing…',
      'Interrupted',
    ];
    for (final status in live) {
      expect(TransferStringUtils.isTerminalStatus(status), isFalse,
          reason: status);
    }
    expect(inferTransferUiPhase('Waiting for acceptance…'),
        TransferUiPhase.waiting);
  });
}
