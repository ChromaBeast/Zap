import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';

void main() {
  TransferProgressSnapshot rec(
          TransferProgressWindowSampler s, int bytes, int ms,
          {int total = 1000000}) =>
      s.record(transferredBytes: bytes, totalBytes: total, nowMs: ms);

  test('first sample is calculating, never "ETA 0 s"', () {
    final s = TransferProgressWindowSampler();
    final snap = rec(s, 0, 0);
    expect(snap.etaState, TransferEtaState.calculating);
    final label = TransferProgressFormatting.etaFor(snap);
    expect(label, 'Calculating…');
    expect(label, isNot(contains('0 s')));
  });

  test('steady progress becomes an estimate', () {
    final s = TransferProgressWindowSampler();
    rec(s, 0, 0);
    final snap = rec(s, 100000, 1000);
    expect(snap.etaState, TransferEtaState.estimating);
    expect(snap.smoothedSpeedBps, 100000);
    expect(snap.estimatedSecondsRemaining, 9);
    expect(TransferProgressFormatting.etaFor(snap), 'ETA 9 s');
  });

  test('speed is smoothed with an EMA instead of jumping', () {
    final s = TransferProgressWindowSampler(
        currentWindow: const Duration(milliseconds: 1),
        averageWindow: const Duration(seconds: 5));
    rec(s, 0, 0);
    rec(s, 100000, 1000); // 100 kB/s
    final snap = rec(s, 600000, 2000); // instantaneous 500 kB/s
    // 0.3 * 500000 + 0.7 * 100000 = 220000
    expect(snap.smoothedSpeedBps, 220000);
  });

  test('no bytes for over 5 s is stalled and zeroes the speed', () {
    final s = TransferProgressWindowSampler();
    rec(s, 0, 0);
    rec(s, 100000, 1000);
    expect(rec(s, 100000, 5900).etaState, TransferEtaState.estimating);
    final snap = rec(s, 100000, 6100);
    expect(snap.etaState, TransferEtaState.stalled);
    expect(snap.smoothedSpeedBps, 0);
    expect(TransferProgressFormatting.etaFor(snap), 'Stalled');
  });

  test('a stalled transfer recovers when bytes move again', () {
    final s = TransferProgressWindowSampler();
    rec(s, 0, 0);
    rec(s, 100000, 1000);
    rec(s, 100000, 7000);
    final snap = rec(s, 200000, 8000);
    expect(snap.etaState, TransferEtaState.estimating);
  });

  test('a finished transfer is never stalled; reset forgets history', () {
    final s = TransferProgressWindowSampler();
    rec(s, 0, 0, total: 100);
    expect(
        rec(s, 100, 100, total: 100).etaState, isNot(TransferEtaState.stalled));
    expect(rec(s, 100, 20000, total: 100).etaState,
        isNot(TransferEtaState.stalled));
    s.reset();
    expect(rec(s, 0, 30000).etaState, TransferEtaState.calculating);
  });
}
