import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/transfer_outcome.dart';

void main() {
  test('parses canonical tokens back to their outcome', () {
    for (final outcome in TransferOutcome.values) {
      expect(parseTransferOutcome(outcome.token), outcome);
    }
  });

  test('accepts legacy and free-text spellings', () {
    const cases = {
      'Completed': TransferOutcome.completed,
      ' completed ': TransferOutcome.completed,
      'done': TransferOutcome.completed,
      'Accepted': TransferOutcome.completed,
      'Saved to Downloads': TransferOutcome.completed,
      'Skipped': TransferOutcome.skipped,
      'Failed (send)': TransferOutcome.failed,
      'No response': TransferOutcome.failed,
      'Rate limited': TransferOutcome.failed,
      'Cancelled by receiver': TransferOutcome.cancelled,
      'canceled': TransferOutcome.cancelled,
      'timeout': TransferOutcome.timedOut,
      'timedout': TransferOutcome.timedOut,
      'timedOut': TransferOutcome.timedOut,
      'timed_out': TransferOutcome.timedOut,
      'Connection timed out': TransferOutcome.timedOut,
      'Rejected': TransferOutcome.rejected,
      'declined': TransferOutcome.rejected,
    };
    cases.forEach((raw, expected) {
      expect(parseTransferOutcome(raw), expected, reason: raw);
    });
  });

  test('pending, empty and unknown values have no outcome', () {
    for (final raw in [null, '', '  ', 'pending', 'inprogress', 'weird']) {
      expect(parseTransferOutcome(raw), isNull, reason: '$raw');
    }
  });

  test('skipped is a success; rejection is not retryable', () {
    expect(TransferOutcome.skipped.isSuccess, isTrue);
    expect(TransferOutcome.completed.isSuccess, isTrue);
    expect(TransferOutcome.rejected.isFailure, isTrue);
    expect(TransferOutcome.rejected.isRetryable, isFalse);
    expect(TransferOutcome.timedOut.isRetryable, isTrue);
    expect(TransferOutcome.skipped.isRetryable, isFalse);
  });

  test('canonicalTransferStatus keeps unrecognised values', () {
    expect(canonicalTransferStatus('Completed'), 'completed');
    expect(canonicalTransferStatus('timeout'), 'timedout');
    expect(canonicalTransferStatus('pending'), 'pending');
    expect(terminalTransferOutcomeTokens, contains('skipped'));
  });
}
