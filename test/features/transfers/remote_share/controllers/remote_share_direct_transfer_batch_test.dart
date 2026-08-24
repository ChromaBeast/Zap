// Covers remote_share_direct_transfer_batch.dart and
// remote_share_direct_transfer_batch_entries.dart through public
// RemoteShareWorkflow.sendFilesToDeviceBatch (the batch functions are
// library-private). The WebRTCManager is REAL because sendData/
// bindOutgoingTransferToSession are extension methods a Fake cannot
// intercept; a replayed session_created binds the outgoing transfer and the
// send then fails deterministically at the closed data channel. Stubbed:
// DirectTransferService.connectToTarget, orchestration nudges, telemetry,
// session keep-alive and Firebase are faked - see *_fakes.dart.
import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

part 'remote_share_direct_transfer_batch_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  late _RecordingDatabase db;
  late _FakeAuthService authService;
  late _FakeDeviceService deviceService;
  late WebRTCManager webRTCManager;
  late _ScriptedDirectTransferService directService;
  late _StubOrchestration orchestration;
  late _FakeRecoveryService recovery;
  late _RecordingTelemetry telemetry;
  late RemoteShareWorkflow controller;
  late DeviceModel device;

  ActiveTransfer rowById(String id) => controller.activeRemoteTransfers
      .firstWhere((transfer) => transfer.id == id);

  bool sentBlocked(String id) => webRTCManager.debugEvents.any((e) =>
      e.stage == 'send_blocked_data_channel_closed' && e.transferId == id);

  List<String> statusesFor(String id) => telemetry.recordedEvents
      .where((e) => e.$1 == id && e.$2 == 'ui_transfer_updated')
      .map((e) => e.$3?['status'] as String?)
      .whereType<String>()
      .toList();

  Future<ShareableFile> makeFile(String name) async {
    final file = File('${tempDir.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(List.generate(16, (i) => i));
    return ShareableFile(name: name, path: file.path, size: 16);
  }

  bool notReusable() =>
      directService.hasReusableWarmConnection(directService.targets.single);

  Future<void> waitUntil(bool Function() condition) async {
    for (var i = 0; i < 300 && !condition(); i += 1) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  setUpAll(() async {
    // Shared dir: unawaited checksum primes may outlive a single test.
    tempDir = await Directory.systemTemp.createTemp('zap_remote_batch');
  });

  tearDownAll(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    db = _RecordingDatabase();
    authService = _FakeAuthService(uid: 'sender-1');
    deviceService = _FakeDeviceService('device-1');
    telemetry = _RecordingTelemetry();
    webRTCManager = WebRTCManager(auth: authService, db: db);
    directService = _ScriptedDirectTransferService(
      authService: authService,
      deviceService: deviceService,
      sessionReservationService: _StubReservationService(),
      webRTCManager: webRTCManager,
    );
    orchestration = _StubOrchestration();
    recovery = _FakeRecoveryService();
    Zap.put<TransferRecoveryService>(recovery);
    controller = RemoteShareWorkflow(
      authService: authService,
      deviceService: deviceService,
      requestService: TransferRequestService(
        authService: authService,
        db: db,
        firestore: _FakeFirebaseFirestore(),
        functions: _FakeFirebaseFunctions(),
        authGuard: ({bool requireVerifiedEmail = false}) async {},
      ),
      progressService: TransferProgressService(
        db: db,
        sessionService: _StubSessionService(),
        authService: authService,
      ),
      webRTCManager: webRTCManager,
      friendsService: _EmptyFriendsService(),
      telemetry: telemetry,
      directTransferService: directService,
      orchestration: orchestration,
    );
    device = DeviceModel(
      id: 'device-9',
      name: 'My Laptop',
      os: 'Windows',
      lastSeen: DateTime.now(),
      isOnline: true,
    );
  });

  tearDown(() async {
    controller.onClose();
    directService.onClose();
    webRTCManager.dispose();
    db.dispose();
    Zap.reset();
  });

  test('runs a two-file batch to the data channel with metadata and checksums',
      () async {
    final files = [await makeFile('a.txt'), await makeFile('b.txt')];

    await controller.sendFilesToDeviceBatch(files, device);

    expect(directService.targets.single.recipientUid, 'sender-1');
    expect(directService.targets.single.recipientDeviceId, 'device-9');
    expect(orchestration.nudgeFileNames.single, '2 files');

    final rows = controller.activeRemoteTransfers.toList()
      ..sort((a, b) => a.batchIndex!.compareTo(b.batchIndex!));
    expect(rows, hasLength(2));
    expect(rows.map((r) => r.fileName), ['a.txt', 'b.txt']);
    void checkFailedRow(ActiveTransfer r) {
      expect(r.status, 'Failed (send)');
      expect(r.detail, contains('Data channel not open'));
      expect((r.phase, r.actionLabel), (TransferUiPhase.failed, 'Retry'));
      expect(r.secondaryActionLabel, 'Dismiss');
    }
    rows.forEach(checkFailedRow);
    expect(rows.map((r) => (r.batchCount, r.targetLabel, r.isDownload)),
        everyElement((2, 'My Laptop', false)));

    expect(statusesFor(rows[0].id),
        ['Queued in batch…', 'Sending…', 'Failed (send)']);
    expect(statusesFor(rows[1].id), ['Queued in batch…', 'Failed (send)']);
    expect(sentBlocked(rows[0].id), isTrue);
    expect(sentBlocked(rows[1].id), isFalse);
    expect(db.setPaths.where((p) => p.startsWith('transfers/sender-1/')), hasLength(2));
    final started =
        telemetry.recordedEvents.singleWhere((e) => e.$2 == 'send_started');
    expect(started.$1, rows[0].id);
    expect(started.$3, containsPair('batchSize', 2));
    expect(started.$3, containsPair('batchIndex', 1));
    expect(started.$3, containsPair('sessionId', 'session-1'));
    expect(started.$3?['checksumEnabled'], true);

    final job = recovery.jobsForKind(TransferRecoveryKind.remoteDirect);
    expect(job.single.status, 'Failed (send)');
    expect(job.single.files.map((f) => f.transferId).toSet(),
        rows.map((r) => r.id).toSet());
  });

  test('skips checksum when sending to own device on the same network',
      () async {
    deviceService.sameLocalNetwork = true;
    directService.connectionSameLocalNetwork = true;
    final files = [await makeFile('a.txt')];

    await controller.sendFilesToDeviceBatch(files, device);

    final started = telemetry.recordedEvents
        .firstWhere((e) => e.$2 == 'send_started');
    expect(started.$3?['checksumEnabled'], false);
    expect(orchestration.nudgeFileNames.single, 'a.txt');
  });

  test('retry action resends with the same transfer id', () async {
    final files = [await makeFile('a.txt'), await makeFile('b.txt')];

    await controller.sendFilesToDeviceBatch(files, device);

    final victim =
        controller.activeRemoteTransfers.firstWhere((r) => r.fileName == 'a.txt');
    final retriedId = victim.id;
    expect(sentBlocked(retriedId), isTrue);
    victim.action!();

    // Settle the retried attempt so its callbacks cannot race Zap.reset().
    await waitUntil(() =>
        directService.connectCount == 2 &&
        rowById(retriedId).status == 'Failed (send)' &&
        telemetry.recordedEvents.where((e) => e.$2 == 'send_started').length ==
            3);
    final retries = telemetry.recordedEvents
        .where((e) => e.$1 == retriedId && e.$2 == 'send_started')
        .toList();
    expect(retries, hasLength(2));
    expect(sentBlocked(retriedId), isTrue);
    expect(directService.connectCount, 2);
  });

  test('cancel during preparation cancels every remaining entry', () async {
    final files = [await makeFile('a.txt'), await makeFile('b.txt')];
    directService.connectError = _cancelledConnectError;

    await controller.sendFilesToDeviceBatch(files, device);

    expect(controller.activeRemoteTransfers.map((r) => (r.status, r.phase)),
        everyElement(('Cancelled', TransferUiPhase.cancelled)));
    expect(notReusable(), isFalse);
    expect(recovery.jobsForKind(TransferRecoveryKind.remoteDirect), isEmpty);
  });

  test('connection timeout fails the whole batch as Failed (connect)',
      () async {
    final files = [await makeFile('a.txt'), await makeFile('b.txt')];
    directService.connectError = TimeoutException('connect timed out');

    await controller.sendFilesToDeviceBatch(files, device);

    for (final r in controller.activeRemoteTransfers) {
      expect(r.status, 'Failed (connect)');
      expect(r.detail, 'Connection timed out. Please retry.');
      expect((r.phase, r.actionLabel), (TransferUiPhase.failed, 'Retry'));
    }
    expect(db.updatePaths, isNotEmpty);
    expect(notReusable(), isFalse);
  });

  test('StateError during preparation fails the batch as Failed (prepare)',
      () async {
    final files = [await makeFile('a.txt'), await makeFile('b.txt')];
    directService.connectError = StateError('Radio unavailable');

    await controller.sendFilesToDeviceBatch(files, device);

    for (final r in controller.activeRemoteTransfers) {
      expect((r.status, r.detail, r.phase),
          ('Failed (prepare)', 'Radio unavailable', TransferUiPhase.failed));
    }
    expect(notReusable(), isFalse);
  });

  test('status callbacks reach remaining entries once per unique status',
      () async {
    final files = [await makeFile('a.txt'), await makeFile('b.txt')];
    directService.statusSequence = [
      'Waiting for peer…',
      'Waiting for peer…',
      'Connected',
    ];

    await controller.sendFilesToDeviceBatch(files, device);

    for (final transfer in controller.activeRemoteTransfers) {
      final statuses = statusesFor(transfer.id);
      expect(statuses.where((s) => s == 'Waiting for peer…'), hasLength(1));
      expect(statuses.where((s) => s == 'Connected'), hasLength(1));
    }
  });

  test('empty batch is a no-op', () async {
    await controller.sendFilesToDeviceBatch(const [], device);

    expect(controller.activeRemoteTransfers, isEmpty);
    expect(directService.connectCount, 0);
  });
}
