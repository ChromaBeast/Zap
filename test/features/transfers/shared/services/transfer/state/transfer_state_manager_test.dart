import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/state/transfer_state_manager.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

ActiveTransfer transfer(String id,
        [TransferUiPhase phase = TransferUiPhase.transferring]) =>
    ActiveTransfer(
        id: id,
        fileName: '$id.txt',
        status: 'Sending',
        progress: 0,
        isDownload: false,
        phase: phase);

void main() {
  test('replacement keeps one transfer and source queries follow replacement',
      () async {
    final manager = TransferStateManager();
    addTearDown(manager.onClose);
    final events = <TransferEvent>[];
    final sub = manager.events.listen(events.add);
    addTearDown(sub.cancel);
    manager.addTransfer(transfer('a'), source: TransferSource.webrtc);
    manager.addTransfer(transfer('a').copyWith(fileName: 'new.txt'),
        source: TransferSource.lanSocket);
    manager.addTransfer(transfer('b'), source: TransferSource.nearbyNative);
    await Future<void>.delayed(Duration.zero);
    expect(manager.activeTransfers, hasLength(2));
    expect(manager.getTransfer('a')!.fileName, 'new.txt');
    expect(manager.getTransfersBySource(TransferSource.webrtc), isEmpty);
    expect(
        manager.getTransfersBySource(TransferSource.lanSocket).single.id, 'a');
    expect(manager.getTransferSource('a'), TransferSource.lanSocket);
    expect(events.map((e) => e.type), everyElement(TransferEventType.added));
    manager.removeTransfer('missing');
    manager.updateTransfer('missing', progress: 1);
    expect(manager.getTransfer('missing'), isNull);
  });

  test('cancellation awaits transport then publishes terminal progress',
      () async {
    final manager = TransferStateManager();
    addTearDown(manager.onClose);
    var cancelled = false;
    manager.addTransfer(transfer('a'), source: TransferSource.webrtc,
        onCancel: () async {
      cancelled = true;
    });
    await manager.cancelTransfer('a');
    expect(cancelled, isTrue);
    expect(manager.getTransfer('a')!.phase, TransferUiPhase.cancelled);
    expect(manager.getTransfer('a')!.status, 'Cancelled');
    manager.clearAll();
    await manager.cancelTransfer('missing');
  });

  test('terminal dismissal deadlines differ and a retry cancels dismissal', () {
    fakeAsync((async) {
      final manager = TransferStateManager();
      final events = <TransferEvent>[];
      manager.events.listen(events.add);
      for (final id in ['done', 'failed', 'cancelled', 'retry']) {
        manager.addTransfer(transfer(id), source: TransferSource.lanSocket);
      }
      manager.updateTransfer('done',
          phase: TransferUiPhase.completed,
          progress: 1,
          detail: 'Saved',
          etaRemaining: Duration.zero);
      manager.updateTransfer('failed', phase: TransferUiPhase.failed);
      manager.updateTransfer('cancelled', phase: TransferUiPhase.cancelled);
      manager.updateTransfer('retry', phase: TransferUiPhase.failed);
      manager.updateTransfer('retry', phase: TransferUiPhase.transferring);
      expect(manager.completedTransfers.single.id, 'done');
      expect(manager.failedTransfers.single.id, 'failed');
      expect(manager.activeTransfersOnly.single.id, 'retry');
      async.elapse(const Duration(seconds: 3));
      expect(manager.getTransfer('done'), isNull);
      expect(manager.getTransfer('failed'), isNotNull);
      async.elapse(const Duration(seconds: 3));
      expect(manager.activeTransfers.single.id, 'retry');
      expect(
          events
              .where((e) => e.type == TransferEventType.removed)
              .map((e) => e.transferId),
          ['done', 'failed', 'cancelled']);
      manager.onClose();
    });
  });

  test(
      'clearing terminal transfers preserves active transfers and emits removals',
      () async {
    final manager = TransferStateManager();
    addTearDown(manager.onClose);
    final events = <TransferEvent>[];
    manager.events.listen(events.add);
    for (final phase in [
      TransferUiPhase.completed,
      TransferUiPhase.failed,
      TransferUiPhase.cancelled,
      TransferUiPhase.transferring
    ]) {
      manager.addTransfer(transfer(phase.name, phase),
          source: TransferSource.webrtc);
    }
    manager.clearTerminalTransfers();
    expect(manager.activeTransfers.single.id, 'transferring');
    expect(manager.getTransferSource('failed'), isNull);
    manager.clearAll();
    await Future<void>.delayed(Duration.zero);
    expect(
        events.where((e) => e.type == TransferEventType.removed), hasLength(4));
    expect(manager.activeTransfers, isEmpty);
  });

  test('closing cancels terminal timers before the event stream closes', () {
    fakeAsync((async) {
      final manager = TransferStateManager();
      manager.addTransfer(transfer('a'), source: TransferSource.webrtc);
      manager.updateTransfer('a', phase: TransferUiPhase.failed);
      manager.onClose();
      async.elapse(const Duration(seconds: 10));
      expect(async.pendingTimers, isEmpty);
    });
  });
}
