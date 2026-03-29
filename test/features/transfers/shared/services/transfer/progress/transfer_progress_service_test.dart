import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';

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

  group('TransferProgressService.watchProgress', () {
    late _FakeFirebaseDatabase db;
    late _FakeDatabaseReference ref;
    late TransferProgressService service;

    setUp(() {
      ref = _FakeDatabaseReference();
      db = _FakeFirebaseDatabase(ref: ref);
      service = TransferProgressService(db: db);
    });

    test('re-arms the timeout after a null snapshot', () {
      fakeAsync((async) {
        final harness = _TransferProgressWatchHarness(
          service: service,
          ref: ref,
        );
        addTearDown(harness.dispose);

        harness.watch(timeout: const Duration(seconds: 5));

        async.elapse(const Duration(seconds: 4));
        harness.emit(null);
        async.elapse(const Duration(seconds: 4));

        expect(harness.reportedErrors, isEmpty);
        expect(harness.progressValues, isEmpty);

        async.elapse(const Duration(seconds: 1));
        expect(harness.reportedErrors, hasLength(1));
        expect(harness.reportedErrors.single, isA<TimeoutException>());
      });
    });

    test('cancels on terminal statuses', () {
      for (final terminalStatus in [
        TransferProgressStatus.done,
        TransferProgressStatus.cancelled,
      ]) {
        fakeAsync((async) {
          final harness = _TransferProgressWatchHarness(
            service: service,
            ref: ref,
          );
          addTearDown(harness.dispose);

          harness.watch(timeout: const Duration(seconds: 5));
          harness.emit(
            _progressNode(
              progress: 1.0,
              status: terminalStatus,
            ),
          );

          expect(harness.progressValues, [1.0]);
          expect(harness.statusValues, [terminalStatus]);

          async.elapse(const Duration(seconds: 10));
          expect(harness.reportedErrors, isEmpty);

          harness.emit(
            _progressNode(
              progress: 0.25,
              status: TransferProgressStatus.transferring,
            ),
          );

          expect(harness.progressValues, [1.0]);
          expect(harness.statusValues, [terminalStatus]);
        });
      }
    });

    test('reports permission denied reads and stops watching', () {
      fakeAsync((async) {
        final harness = _TransferProgressWatchHarness(
          service: service,
          ref: ref,
        );
        addTearDown(harness.dispose);

        harness.watch(timeout: const Duration(seconds: 5));
        harness.emitError(Exception('permission-denied'));

        expect(harness.reportedErrors, hasLength(1));
        expect(
          service.isPermissionDeniedReadError(harness.reportedErrors.single),
          isTrue,
        );

        async.elapse(const Duration(seconds: 10));
        expect(harness.reportedErrors, hasLength(1));
      });
    });

    test('keeps the watch alive after soft errors until inactivity timeout',
        () {
      fakeAsync((async) {
        final harness = _TransferProgressWatchHarness(
          service: service,
          ref: ref,
        );
        addTearDown(harness.dispose);

        harness.watch(timeout: const Duration(seconds: 5));

        async.elapse(const Duration(seconds: 4));
        harness.emitError(Exception('temporary network hiccup'));

        expect(harness.reportedErrors, isEmpty);

        async.elapse(const Duration(seconds: 4));
        expect(harness.reportedErrors, isEmpty);

        async.elapse(const Duration(seconds: 1));
        expect(harness.reportedErrors, hasLength(1));
      });
    });
  });
}

TransferProgressNode _progressNode({
  required double progress,
  required String status,
}) {
  return TransferProgressNode(
    fileName: 'sample.txt',
    fileSize: 12,
    recipientUid: 'recipient-1',
    progress: progress,
    status: status,
  );
}

class _TransferProgressWatchHarness {
  _TransferProgressWatchHarness({
    required this.service,
    required this.ref,
  }) {
    ref.events = _events;
  }

  final TransferProgressService service;
  final _FakeDatabaseReference ref;
  final _events = StreamController<DatabaseEvent>.broadcast(sync: true);
  final progressValues = <double>[];
  final statusValues = <String>[];
  final reportedErrors = <Object>[];

  void watch({required Duration timeout}) {
    service.watchProgress(
      senderUid: 'sender-1',
      transferId: 'transfer-1',
      onProgress: progressValues.add,
      onStatus: statusValues.add,
      onError: reportedErrors.add,
      timeout: timeout,
    );
  }

  void emit(TransferProgressNode? node) {
    _events.add(_FakeDatabaseEvent(
      snapshot: _FakeDatabaseSnapshot(value: node?.toJson()),
    ));
  }

  void emitError(Object error) {
    _events.addError(error);
  }

  void dispose() {
    service.cancelWatch('transfer-1');
    _events.close();
  }
}

class _FakeFirebaseDatabase implements FirebaseDatabase {
  _FakeFirebaseDatabase({required _FakeDatabaseReference ref}) : _ref = ref;

  final _FakeDatabaseReference _ref;

  @override
  DatabaseReference ref([String? path]) => _ref;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDatabaseReference implements DatabaseReference {
  StreamController<DatabaseEvent>? events;

  @override
  Stream<DatabaseEvent> get onValue => events!.stream;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDatabaseEvent implements DatabaseEvent {
  _FakeDatabaseEvent({required this.snapshot});

  @override
  final DataSnapshot snapshot;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDatabaseSnapshot implements DataSnapshot {
  _FakeDatabaseSnapshot({required this.value});

  @override
  final Object? value;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
