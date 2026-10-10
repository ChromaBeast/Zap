import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/terminal/web_rtc_terminal_effects.dart';
import 'package:zap/shared/state/zap.dart';
import '../requests/transfer_request_lifecycle_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    Zap.testMode = true;
  });
  test('receiver finalization writes matching canonical runtime outcomes',
      () async {
    final db = RequestDatabase();
    addTearDown(db.dispose);
    final progress = TransferProgressService(db: db);
    for (final status in ['completed', 'skipped', 'failed', 'cancelled']) {
      WebRtcTerminalEffects.recordProgress(
          service: progress,
          runtimeOwner: 'sender',
          transferId: status,
          defaultCancelActor: 'receiver',
          finalization: WebRTCTransferFinalization(
              transferId: status, status: status, detail: 'detail'));
    }
    await Future<void>.delayed(Duration.zero);
    final completed = db.refs['transfers/sender/completed']!.updates.single;
    expect(completed['stage'], 'completed');
    expect(completed['progress'], 1);
    expect(completed['senderState'], 'completed');
    expect(completed['receiverState'], 'completed');
    final skipped = db.refs['transfers/sender/skipped']!.updates.single;
    expect(skipped['completionReason'], 'skipped');
    expect(skipped['terminalDetail'], 'detail');
    final failed = db.refs['transfers/sender/failed']!.updates.single;
    expect(failed['stage'], 'failed');
    expect(failed['failureReason'], 'detail');
    final cancelled = db.refs['transfers/sender/cancelled']!.updates.single;
    expect(cancelled['stage'], 'cancelled');
    expect(cancelled['cancelledBy'], 'receiver');
  });
  test('explicit cancel actor wins; unknown runtime owner does not write',
      () async {
    final db = RequestDatabase();
    addTearDown(db.dispose);
    final progress = TransferProgressService(db: db);
    WebRtcTerminalEffects.recordProgress(
        service: progress,
        runtimeOwner: null,
        transferId: 'a',
        defaultCancelActor: 'receiver',
        finalization: const WebRTCTransferFinalization(
            transferId: 'a', status: 'failed'));
    expect(db.paths, isEmpty);
    WebRtcTerminalEffects.recordProgress(
        service: progress,
        runtimeOwner: 'sender',
        transferId: 'a',
        defaultCancelActor: 'receiver',
        finalization: const WebRTCTransferFinalization(
            transferId: 'a', status: 'cancelled', actor: 'sender'));
    await Future<void>.delayed(Duration.zero);
    expect(
        db.refs['transfers/sender/a']!.updates.single['cancelledBy'], 'sender');
    WebRtcTerminalEffects.recordProgress(
        service: progress,
        runtimeOwner: 'sender',
        transferId: 'failed',
        defaultCancelActor: 'receiver',
        finalization: const WebRTCTransferFinalization(
            transferId: 'failed', status: 'failed'));
    await Future<void>.delayed(Duration.zero);
    expect(db.refs['transfers/sender/failed']!.updates.single['failureReason'],
        'Failed to save file');
  });
}
