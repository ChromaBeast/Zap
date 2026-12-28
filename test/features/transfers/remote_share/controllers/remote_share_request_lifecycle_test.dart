import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/src/pigeon/messages.pigeon.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/l10n/app_copy.dart';

import '../../../../shared/get_storage_test_support.dart';
import '../../shared/services/transfer/requests/transfer_request_lifecycle_fakes.dart';
import '../../shared/services/networking/webrtc/peer_test_support.dart';
import '../../shared/services/networking/webrtc/transfer_workflow_support.dart';
part 'remote_share_request_lifecycle_test_fakes.dart';
part 'remote_share_progress_test_cases.dart';
part 'remote_share_accept_test_cases.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(_coreChannelName, (ByteData? message) async {
      final response = CoreInitializeResponse(
        name: '[DEFAULT]',
        options: CoreFirebaseOptions(
          apiKey: 'test',
          appId: 'test',
          messagingSenderId: 'test',
          projectId: 'test',
        ),
        pluginConstants: <String?, Object?>{},
      );
      return _TestPigeonCodec().encodeMessage(<Object?>[
        <CoreInitializeResponse>[response]
      ]);
    });
    await Firebase.initializeApp();
    // Open the default GetStorage box in a real zone, as the test bundle
    // does; a widget test opening it first would leave it stuck in fake time.
    await initTestStorage('remote_share_lifecycle');
    await GetStorage.init();
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(_coreChannelName, null);
  });

  late _RecordingDatabase db;
  late _StubFriendsService friends;
  late WebRTCManager webRTCManager;
  late _FakeRecoveryService recovery;
  late RemoteShareWorkflow controller;
  late RequestFunctions functions;
  late TransferRequestService requests;
  late _StubOrchestration orchestration;
  late _StubDeviceService device;
  var disposed = false;

  setUp(() async {
    await Zap.reset();
    disposed = false;
    Zap.testMode = true;
    _registerTransientMocks();
    db = _RecordingDatabase();
    webRTCManager = WebRTCManager(
      auth: _FakeAuthService(uid: 'sender-1'),
      db: db,
      peerConnectionFactory: (_) async => RecordingPeer(),
    );
    friends = _StubFriendsService();
    recovery = _FakeRecoveryService();
    orchestration = _StubOrchestration();
    device = _StubDeviceService('device-1');
    Zap.put<TransferRecoveryService>(recovery);
    friends.roster.single.isOnline.value = true;
    functions = RequestFunctions();
    requests = TransferRequestService(
        authService: _FakeAuthService(uid: 'sender-1'),
        db: db,
        firestore: _FakeFirebaseFirestore(),
        functions: functions,
        authGuard: ({bool requireVerifiedEmail = false}) async {});
    Zap.put<FriendShareRuntimeService>(_Runtime());
    controller = RemoteShareWorkflow(
      webRTCManager: webRTCManager,
      requestService: requests,
      progressService: TransferProgressService(
        db: db,
        sessionService: _StubSessionService(),
        authService: _FakeAuthService(uid: 'sender-1'),
      ),
      deviceService: device,
      authService: _FakeAuthService(uid: 'sender-1'),
      friendsService: friends,
      telemetry: TransferTelemetryService(),
      directTransferService: _StubDirectTransferService(),
      orchestration: orchestration,
    );
  });

  tearDown(() async {
    if (!disposed) {
      controller.onClose();
      webRTCManager.dispose();
    }
    db.dispose();
    await Zap.reset();
  });

  Future<void> finish(WidgetTester tester) async {
    controller.onClose();
    webRTCManager.dispose();
    disposed = true;
    await tester.pump();
  }

  _registerProgressCases(() => controller, () => db, finish);
  _registerAcceptCases();

  for (final outcome in [
    'rejected',
    'missing-device',
    'permission',
    'network',
    'timeout'
  ]) {
    testWidgets(
        'remote friend request $outcome exposes retry and preserves recovery',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
          navigatorKey: appRootNavigatorKey,
          home: const Scaffold(body: SizedBox.shrink())));
      controller.onInit();
      await controller.initiateUserTransfer(
          ShareableFile(name: 'a', size: 10), 'friend-1',
          transferId: 'a');
      final ref = db.refs['users/friend-1/transfer_requests/request']!;
      switch (outcome) {
        case 'rejected':
          ref.emit({'status': 'rejected'});
        case 'missing-device':
          ref.emit({'status': 'accepted'});
        case 'permission':
          ref.fail(StateError('permission-denied'));
        case 'network':
          ref.fail(StateError('network'));
        case 'timeout':
          await tester.pump(const Duration(seconds: 61));
      }
      await tester.pump();
      final expected = switch (outcome) {
        'rejected' => 'Rejected',
        'permission' => 'Request unavailable',
        'timeout' => 'No response',
        _ => 'Failed (request)',
      };
      expect(controller.activeRemoteTransfers.single.status, expected);
      // A late progress event must neither revive the row nor publish
      // "transferring" to the RTDB node other devices watch.
      final progressRef = db.ref('transfers/sender-1/a') as _RecordingRef;
      final writesBefore = progressRef.updates.length;
      webRTCManager.debugNotifyProgress('a', 0.5);
      await tester.pump();
      expect(controller.activeRemoteTransfers.single.status, expected);
      expect(progressRef.updates, hasLength(writesBefore));
      expect(controller.activeRemoteTransfers.single.action, isNotNull);
      expect(recovery.jobs.single.status, expected);
      controller.activeRemoteTransfers.single.secondaryAction!();
      expect(controller.activeRemoteTransfers, isEmpty);
      expect(recovery.jobs, isEmpty);
      await tester.pump(TransferProgressService.defaultTerminalRetention);
      await finish(tester);
    });
  }
  for (final failure in [
    ZapCallableException('internal', 'down'),
    StateError('network')
  ]) {
    testWidgets('failed request dispatch retains source for retry: $failure',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
          navigatorKey: appRootNavigatorKey,
          home: const Scaffold(body: SizedBox.shrink())));
      orchestration.error = failure;
      await controller.initiateUserTransfer(
          ShareableFile(name: 'a', size: 10), 'friend-1',
          transferId: 'a');
      expect(
          controller.activeRemoteTransfers.single.status, 'Failed (request)');
      expect(controller.activeRemoteTransfers.single.actionLabel, 'Retry');
      expect(recovery.jobs.single.files.single.transferId, 'a');
      await tester.pump(TransferProgressService.defaultTerminalRetention);
      await finish(tester);
    });
  }
  testWidgets('retrying a failed send restarts its card instead of adding one',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        navigatorKey: appRootNavigatorKey,
        home: const Scaffold(body: SizedBox.shrink())));
    orchestration.error = StateError('network');
    await controller.initiateUserTransfer(
        ShareableFile(name: 'a', size: 10), 'friend-1',
        transferId: 'a');
    expect(controller.activeRemoteTransfers.single.phase.isTerminal, isTrue);

    orchestration.error = null;
    controller.activeRemoteTransfers.single.action!();
    await tester.pump();

    // One card, and the retry's updates reach it rather than a stale copy.
    final card = controller.activeRemoteTransfers.single;
    expect(card.id, 'a');
    expect(card.phase.isTerminal, isFalse);
    expect(card.status, isNot('Preparing…'));
    await tester.pump(TransferProgressService.defaultTerminalRetention);
    await finish(tester);
  });
  testWidgets('waiting requests are shown ten at a time, oldest first',
      (tester) async {
    TransferRequest request(int i) => TransferRequest.fromMap('r$i', {
          'status': 'pending',
          'senderName': 'Ann',
          'fileName': 'file $i',
          'fileSize': 10,
        });
    List<String> cards() =>
        controller.activeRemoteTransfers.map((t) => t.id).toList();
    requests.incomingRequests.addAll([for (var i = 0; i < 12; i++) request(i)]);
    controller.promptIncomingRequestDialog();
    expect(cards(), [for (var i = 0; i < 10; i++) 'remote_request:r$i']);
    requests.incomingRequests.removeAt(0);
    controller.promptIncomingRequestDialog();
    expect(cards(), hasLength(10));
    expect(cards().last, 'remote_request:r10');
    await finish(tester);
  });

  testWidgets(
      'incoming request cards accept a batch and decline another request',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        navigatorKey: appRootNavigatorKey,
        home: const Scaffold(body: SizedBox.shrink())));
    requests.incomingRequests.add(TransferRequest.fromMap('incoming', {
      'status': 'pending',
      'senderId': 'friend-1',
      'senderName': 'Ann',
      'fileName': 'folder',
      'fileSize': 20,
      'files': [
        {
          'fileName': 'a',
          'fileSize': 10,
          'senderTransferId': 'a',
          'relativePath': 'folder/a'
        },
        {
          'fileName': 'b',
          'fileSize': 10,
          'senderTransferId': 'b',
          'relativePath': 'folder/b'
        },
      ]
    }));
    expect(controller.promptIncomingRequestDialog(), isTrue);
    expect(controller.activeRemoteTransfers.single.fileName,
        '2 files from folder/');
    controller.activeRemoteTransfers.single.action!();
    await tester.pump();
    expect(controller.activeRemoteTransfers.map((t) => t.id), ['a', 'b']);
    expect(controller.activeRemoteTransfers.every((t) => t.isDownload), isTrue);
    expect(functions.calls.single.payload['action'], 'accepted');
    requests.incomingRequests.clear();
    requests.incomingRequests.add(TransferRequest.fromMap('decline', {
      'status': 'pending',
      'senderName': 'Ann',
      'fileName': 'c',
      'fileSize': 10
    }));
    controller.promptIncomingRequestDialog();
    controller.activeRemoteTransfers.last.secondaryAction!();
    await tester.pump();
    expect(functions.calls.last.payload['action'], 'rejected');
    expect(controller.activeRemoteTransfers.map((t) => t.id), ['a', 'b']);
    requests.incomingRequests.clear();
    expect(controller.promptIncomingRequestDialog(), isFalse);
    await finish(tester);
  });
}
