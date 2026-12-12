// Covers friend_share_preflight.dart via public sendToFriend/sendBatchToFriend
// (the preflight extension members are library-private). Host: concrete
// FriendShareWorkflow with REAL WebRTCManager/FriendsService subclasses over
// inert deps - their verifyPeerConnectionSupport / ensureListening /
// loadCachedFriends / isFriendOnline are extension methods whose static
// dispatch a Fake cannot intercept. Peer support comes from mocking the
// flutter_webrtc channel; the unsupported branch removes it. A null FirebaseAuth
// user no-ops friends lifecycle extensions; the overridden instance `friends`
// getter serves the roster and real isFriendOnline sees everyone offline.
// ensureFriendRequest throws so a passed preflight stops at the request phase.
import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/src/pigeon/messages.pigeon.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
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

part 'friend_share_preflight_test_fakes.dart';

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
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(_coreChannelName, null);
  });

  late _RecordingDatabase db;
  late _StubFriendsService friends;
  late WebRTCManager webRTCManager;
  late _FakeRecoveryService recovery;
  late FriendShareWorkflow controller;

  List<WebRTCDebugEvent> eventsFor(String stage) => webRTCManager.debugEvents
      .where((event) => event.stage == stage)
      .toList(growable: false);

  ShareableFile file(String name, int size) =>
      ShareableFile(name: name, size: size);

  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    _registerTransientMocks();
    db = _RecordingDatabase();
    webRTCManager = WebRTCManager(
      auth: _FakeAuthService(uid: 'sender-1'),
      db: db,
    );
    friends = _StubFriendsService();
    recovery = _FakeRecoveryService();
    Zap.put<TransferRecoveryService>(recovery);
    controller = FriendShareWorkflow(
      webRTCManager: webRTCManager,
      requestService: TransferRequestService(
        authService: _FakeAuthService(uid: 'sender-1'),
        db: db,
        firestore: _FakeFirebaseFirestore(),
        functions: _FakeFirebaseFunctions(),
        authGuard: ({bool requireVerifiedEmail = false}) async {},
      ),
      progressService: TransferProgressService(
        db: db,
        sessionService: _StubSessionService(),
        authService: _FakeAuthService(uid: 'sender-1'),
      ),
      deviceService: _StubDeviceService('device-1'),
      authService: _FakeAuthService(uid: 'sender-1'),
      friendsService: friends,
      telemetry: TransferTelemetryService(),
      directTransferService: _StubDirectTransferService(),
      orchestration: _StubOrchestration(),
    );
  });

  tearDown(() async {
    controller.onClose();
    webRTCManager.dispose();
    db.dispose();
    await Zap.reset();
  });

  test('rejects an invalid file before checking peer support', () async {
    await controller.sendToFriend(file('zero.txt', 0), 'friend-1');

    expect(controller.transfers, isEmpty);
    expect(eventsFor('transfer_admission_acquired'), isEmpty);
  });

  test('rejects an oversized file before checking peer support', () async {
    await controller.sendToFriend(
      file('huge.txt', 2 * 1024 * 1024 * 1024 + 1),
      'friend-1',
    );

    expect(controller.transfers, isEmpty);
    expect(eventsFor('transfer_admission_acquired'), isEmpty);
  });

  test('aborts when the device cannot establish peer connections', () async {
    // Remove the platform mock so the real probe fails.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_webrtcChannel, null);

    await controller.sendToFriend(file('a.txt', 128), 'friend-1');

    expect(controller.transfers, isEmpty);
    expect(eventsFor('transfer_admission_acquired'), isEmpty);
    _registerTransientMocks();
  });

  test('requires the target user to be a friend', () async {
    friends.roster.clear();

    await controller.sendToFriend(file('a.txt', 128), 'stranger-1');

    expect(controller.transfers, isEmpty);
    expect(eventsFor('transfer_admission_acquired'), isEmpty);
  });

  test('batch with any invalid file is rejected without touching WebRTC',
      () async {
    await controller.sendBatchToFriend(
      [file('a.txt', 128), file('broken.txt', 0)],
      'friend-1',
    );

    expect(controller.transfers, isEmpty);
    expect(eventsFor('transfer_admission_acquired'), isEmpty);
  });

  test('batch whose cumulative size exceeds the cap is rejected', () async {
    await controller.sendBatchToFriend([
      file('a.txt', 2 * 1024 * 1024 * 1024 - 100),
      file('b.txt', 200),
    ], 'friend-1');

    expect(controller.transfers, isEmpty);
    expect(eventsFor('transfer_admission_acquired'), isEmpty);
  });

  testWidgets(
      'rostered friend is treated as offline; send-anyway reaches request phase',
      (tester) async {
    // The real isFriendOnline extension sees an empty presence list, so the
    // confirm dialog is part of every passed-preflight run.
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      home: const Scaffold(body: SizedBox.shrink()),
    ));
    await tester.pump();

    final done = controller.sendToFriend(file('a.txt', 128), 'friend-1');
    await tester.pump();
    expect(Zap.isDialogOpen ?? false, isTrue);
    Zap.back(result: true);
    await tester.pump();
    await done;

    final row = controller.transfers.single;
    expect(row.status, 'Failed (request)');
    expect(row.detail, 'functions down');
    expect(row.phase, TransferUiPhase.failed);
    expect(row.actionLabel, 'Retry');
    final acquisitions = eventsFor('transfer_admission_acquired');
    expect(acquisitions.single.data['context'], startsWith('friend_send:'));
    expect(
      eventsFor('transfer_admission_released')
          .map((event) => event.data['reason']),
      contains('friend_send_finished'),
    );
    expect(
      recovery.jobsForKind(TransferRecoveryKind.friendShare).single.status,
      'Failed (request)',
    );
    if (Zap.isDialogOpen ?? false) {
      Zap.back(closeOverlays: true);
      await tester.pump();
    }
    await tester.pump(TransferProgressService.defaultTerminalRetention);
  });

  testWidgets(
      'batch preflight shows the offline confirm once; send-anyway covers rows',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      home: const Scaffold(body: SizedBox.shrink()),
    ));
    await tester.pump();

    final done = controller.sendBatchToFriend(
      [file('a.txt', 64), file('b.txt', 64)],
      'friend-1',
      friendName: 'Ann',
    );
    await tester.pump();
    expect(Zap.isDialogOpen ?? false, isTrue);
    Zap.back(result: true);
    await tester.pump();
    await done;

    final rows = controller.transfers.toList()
      ..sort((a, b) => a.batchIndex!.compareTo(b.batchIndex!));
    expect(rows, hasLength(2));
    expect(rows.every((r) => r.status == 'Failed (request)'), isTrue);
    expect(rows.every((r) => r.detail == 'functions down'), isTrue);
    expect(rows.every((r) => r.actionLabel == 'Retry batch'), isTrue);
    expect(rows.every((r) => r.targetLabel == 'Ann'), isTrue);
    final acquisitions = eventsFor('transfer_admission_acquired');
    expect(acquisitions.single.data['context'], startsWith('friend_batch:'));
    expect(
      eventsFor('transfer_admission_released')
          .map((event) => event.data['reason']),
      contains('friend_batch_finished'),
    );
    if (Zap.isDialogOpen ?? false) {
      Zap.back(closeOverlays: true);
      await tester.pump();
    }
    await tester.pump(TransferProgressService.defaultTerminalRetention);
  });

  testWidgets('offline friend can decline the offline-send warning',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      home: const Scaffold(body: SizedBox.shrink()),
    ));
    await tester.pump();

    final done = controller.sendToFriend(
      file('a.txt', 128),
      'friend-1',
      friendName: 'Ann',
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(Zap.isDialogOpen ?? false, isTrue);
    expect(find.text('Cancel'), findsOneWidget);
    Zap.back(result: false);
    await tester.pump();
    await done;

    expect(controller.transfers, isEmpty);
    expect(eventsFor('transfer_admission_acquired'), isEmpty);
  });
}
