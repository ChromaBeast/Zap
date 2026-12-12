import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/state/zap.dart';

import 'webrtc_manager_test_fakes.dart';

/// Coverage for the public cleanup API (webrtc_connection_cleanup.dart):
/// closeTransferSession / canReuseTransferSession / dispose-driven
/// _resetConnectionArtifacts branches reachable without live RTCPeerConnections.
///
/// Sessions are created through the public bindOutgoingTransferToSession seam,
/// which internally calls _resolveSessionForTransfer(activate: true).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeWebRTCAuthService authService;
  late FakeSignalFirebaseDatabase firebaseDatabase;
  late FakeTurnCredentialsService turnService;
  late WebRTCManager manager;

  var disposedInTest = false;

  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    disposedInTest = false;
    authService = FakeWebRTCAuthService(uid: 'cleanup-uid');
    firebaseDatabase = FakeSignalFirebaseDatabase();
    turnService = FakeTurnCredentialsService();
    manager = WebRTCManager(
      auth: authService,
      db: firebaseDatabase,
      turnCredentialsService: turnService,
    );
  });

  tearDown(() {
    // ChangeNotifier asserts on double disposal; skip when the test itself
    // already exercised dispose().
    if (!disposedInTest) manager.dispose();
    firebaseDatabase.dispose();
    Zap.reset();
  });

  List<WebRTCTransferAdmission> admissions() =>
      manager.activeTransferAdmissions.toList(growable: false);

  test('keepWarm short-circuits before any artifact reset', () async {
    await manager.closeTransferSession(
      transferSessionId: 'warm-1',
      reason: 'reconnect-pending',
      keepWarm: true,
    );

    final stages = manager.debugEvents.map((event) => event.stage).toList();
    expect(stages, ['connection_kept_warm']);
    expect(manager.debugEvents.single.data['reason'], 'reconnect-pending');
    expect(
      manager.debugEvents.single.transferId,
      'warm-1',
      reason: 'debug builds store raw transfer ids',
    );
  });

  test(
      'closing an unknown session logs the missing-session branch and is safe to repeat',
      () async {
    await manager.closeTransferSession(
      transferSessionId: 'ghost',
      reason: 'first-close',
    );

    expect(
      manager.debugEvents.map((event) => event.stage),
      ['connection_artifacts_reset_missing_session'],
      reason: 'the missing-slot warning belongs to the targeted branch only',
    );
    final missing = manager.debugEvents.single;
    expect(missing.data['targetTransferSessionId'], 'ghost');
    expect(missing.data['reason'], 'first-close');

    // Second close takes exactly the same path: no crash, one more event.
    await manager.closeTransferSession(
      transferSessionId: 'ghost',
      reason: 'second-close',
    );
    final missingCount = manager.debugEvents
        .where((event) =>
            event.stage == 'connection_artifacts_reset_missing_session')
        .length;
    expect(missingCount, 2);
    expect(admissions(), isEmpty);
  });

  test('close removes a registered transfer slot even with no stored session',
      () async {
    final acquired = manager.tryAcquireTransferAdmission(
      const WebRTCTransferAdmission(
        context: 'ctx-closed-slot',
        kind: WebRTCTransferAdmissionKind.send,
        transferId: 'slot-1',
      ),
    );
    expect(acquired, isTrue);
    expect(admissions(), hasLength(1));

    await manager.closeTransferSession(
      transferSessionId: 'slot-1',
      reason: 'closed-by-owner',
    );

    expect(admissions(), isEmpty);
    expect(
      manager.debugEvents.map((event) => event.stage),
      isNot(contains('connection_cleanup_missing_transfer_slot')),
      reason:
          'slot removal is silent when the admission existed; the missing-slot '
          'warning only fires on the targeted-session branch',
    );
    expect(
      manager.debugEvents.map((event) => event.stage),
      contains('connection_artifacts_reset_missing_session'),
    );
  });

  test(
      'releasing an admission with lingering session state tears down the session',
      () async {
    manager.bindOutgoingTransferToSession(
      transferSessionId: 't1',
      transferId: 'file-1',
      fileName: 'a.txt',
      fileSize: 3,
    );
    expect(
      manager.tryAcquireTransferAdmission(const WebRTCTransferAdmission(
        context: 'ctx-t1',
        kind: WebRTCTransferAdmissionKind.send,
        transferId: 't1',
      )),
      isTrue,
    );

    manager.releaseTransferAdmission(reason: 'done', transferId: 't1');

    final reset = manager.debugEvents.lastWhere(
      (event) => event.stage == 'connection_artifacts_reset',
    );
    expect(reset.data['reason'], 'release_transfer_admission_done');
    expect(reset.data['previousTransferKind'], 'send');
    expect(reset.data['previousTransferId'], 't1');
    expect(reset.data['previousRemoteDeviceId'], isNull);

    final released = manager.debugEvents.last;
    expect(released.stage, 'transfer_admission_released');
    expect(released.data['previousContext'], 'ctx-t1');
    expect(released.data['previousKind'], 'send');
    expect(released.data['previousTransferId'], 't1');

    expect(admissions(), isEmpty);
    expect(manager.connectionState.value, '');
    expect(manager.hasActiveTransfers, isFalse);

    final eventCountAfterFirstRelease = manager.debugEvents.length;
    manager.releaseTransferAdmission(reason: 'done', transferId: 't1');
    expect(manager.debugEvents.length, eventCountAfterFirstRelease,
        reason: 're-release finds no admission and returns silently');
  });

  test(
      'canReuseTransferSession rejects unknown sessions and sessions without a peer connection',
      () async {
    expect(
      manager.canReuseTransferSession(
        transferSessionId: 'nope',
        targetDeviceId: 'device-a',
      ),
      isFalse,
    );

    final eventsBefore = manager.debugEvents.length;
    manager.bindOutgoingTransferToSession(
      transferSessionId: 'pc-less',
      transferId: 'file-2',
      fileName: 'b.txt',
      fileSize: 9,
    );
    expect(
      manager.canReuseTransferSession(
        transferSessionId: 'pc-less',
        targetDeviceId: 'device-b',
      ),
      isFalse,
      reason: 'session exists but has no peer connection/data channel yet',
    );
    expect(manager.debugEvents.length, eventsBefore,
        reason: 'reuse checks are silent');
  });

  test('dispose tears down every session and admission once', () async {
    for (var i = 0; i < 2; i++) {
      manager.bindOutgoingTransferToSession(
        transferSessionId: 's$i',
        transferId: 'file-$i',
        fileName: 'f$i.txt',
        fileSize: i + 1,
      );
      expect(
        manager.tryAcquireTransferAdmission(WebRTCTransferAdmission(
          context: 'ctx-s$i',
          kind: WebRTCTransferAdmissionKind.batch,
          transferId: 's$i',
        )),
        isTrue,
      );
    }
    expect(admissions(), hasLength(2));

    manager.dispose();
    disposedInTest = true;

    expect(admissions(), isEmpty);
    expect(manager.connectionState.value, '');

    // Manager remains usable after dispose: closing a session afterwards
    // still routes through the missing-session branch safely.
    await manager.closeTransferSession(
      transferSessionId: 'after-dispose',
      reason: 'post-dispose',
    );
    expect(
      manager.debugEvents.last.stage,
      'connection_artifacts_reset_missing_session',
    );
  });
}
