import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';

void main() {
  group('TransferProgressThrottleGate', () {
    test('keeps throttle state per transfer id', () {
      final gate = TransferProgressThrottleGate();
      gate.reset('transfer-a');
      gate.reset('transfer-b');

      expect(
        gate.shouldWrite('transfer-a', 0.02, nowMs: 500),
        isTrue,
      );
      gate.recordWrite('transfer-a', 0.02, nowMs: 500);

      expect(
        gate.shouldWrite('transfer-a', 0.03, nowMs: 650),
        isFalse,
      );
      expect(
        gate.shouldWrite('transfer-b', 0.03, nowMs: 650),
        isTrue,
      );

      gate.recordWrite('transfer-b', 0.03, nowMs: 650);

      expect(
        gate.shouldWrite('transfer-a', 0.05, nowMs: 1000),
        isTrue,
      );
      expect(
        gate.shouldWrite('transfer-b', 0.05, nowMs: 1000),
        isFalse,
      );

      expect(
        gate.shouldWrite('transfer-b', 1.0, nowMs: 1000),
        isTrue,
      );
    });
  });

  group('TransferProgressWatchSession', () {
    test('times out only after sustained inactivity', () {
      fakeAsync((async) {
        var timeoutCount = 0;
        final session = TransferProgressWatchSession(
          timeout: const Duration(seconds: 5),
          onTimeout: () => timeoutCount += 1,
        )..start();

        async.elapse(const Duration(seconds: 4));
        expect(timeoutCount, 0);

        session.markActivity();
        async.elapse(const Duration(seconds: 4));
        expect(timeoutCount, 0);

        session.noteSoftError();
        async.elapse(const Duration(seconds: 4));
        expect(timeoutCount, 0);

        async.elapse(const Duration(seconds: 1));
        expect(timeoutCount, 1);

        session.dispose();
        async.elapse(const Duration(seconds: 10));
        expect(timeoutCount, 1);
      });
    });
  });
}
