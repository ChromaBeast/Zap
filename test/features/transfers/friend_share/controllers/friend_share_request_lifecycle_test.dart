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

import '../../shared/services/transfer/requests/transfer_request_lifecycle_fakes.dart';
part 'friend_share_request_lifecycle_test_fakes.dart';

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
  late _StubOrchestration orchestration;
  late _StubDeviceService device;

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
    orchestration = _StubOrchestration();
    device = _StubDeviceService('device-1');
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
      deviceService: device,
      authService: _FakeAuthService(uid: 'sender-1'),
      friendsService: friends,
      telemetry: TransferTelemetryService(),
      directTransferService: _StubDirectTransferService(),
      orchestration: orchestration,
    );
  });

  tearDown(() async {
    controller.onClose();
    webRTCManager.dispose();
    db.dispose();
    await Zap.reset();
  });

  for (final batch in [false, true]) {
    for (final outcome in [
      'rejected',
      'missing-device',
      'permission',
      'network',
      'timeout'
    ]) {
      testWidgets(
          '${batch ? 'batch' : 'single'} request $outcome retains retryable recovery',
          (tester) async {
        // Start without awaiting the transfer's acceptance lifecycle.
        await tester.pumpWidget(MaterialApp(
            navigatorKey: appRootNavigatorKey,
            home: const Scaffold(body: SizedBox.shrink())));
        final file = ShareableFile(name: 'a.txt', size: 10);
        final done = batch
            ? controller.sendBatchToFriend(
                [file, file.copyWith(name: 'b.txt')], 'friend-1',
                friendName: 'Ann', transferIds: ['a', 'b'])
            : controller.sendToFriend(file, 'friend-1',
                friendName: 'Ann', transferId: 'a');
        await tester.pump();
        Zap.back(result: true);
        await tester.pump();
        expect(controller.transfers.first.status, 'Waiting for acceptance…');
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
            await tester.pump(const Duration(seconds: 60));
        }
        await tester.pump();
        await done;
        final expected = switch (outcome) {
          'permission' => 'Request unavailable',
          'network' => 'Failed (send)',
          _ => 'Rejected or timed out',
        };
        expect(controller.transfers.every((row) => row.status == expected),
            isTrue);
        expect(controller.transfers.every((row) => row.action != null), isTrue);
        expect(recovery.jobs.single.status, expected);
        expect(
            webRTCManager.debugEvents
                .where((e) => e.stage == 'transfer_admission_released'),
            isNotEmpty);
        if (outcome != 'network') expect(orchestration.resolved, ['request']);
        await tester.pump(TransferProgressService.defaultTerminalRetention);
      });
    }
    testWidgets(
        '${batch ? 'batch' : 'single'} accepted request fails safely if sender device is unavailable',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
          navigatorKey: appRootNavigatorKey,
          home: const Scaffold(body: SizedBox.shrink())));
      final file = ShareableFile(name: 'a.txt', size: 10);
      final done = batch
          ? controller.sendBatchToFriend(
              [file, file.copyWith(name: 'b.txt')], 'friend-1',
              friendName: 'Ann', transferIds: ['a', 'b'])
          : controller.sendToFriend(file, 'friend-1',
              friendName: 'Ann', transferId: 'a');
      await tester.pump();
      Zap.back(result: true);
      await tester.pump();
      device._deviceId = null;
      db.refs['users/friend-1/transfer_requests/request']!.emit({
        'status': 'accepted',
        'acceptedDeviceId': 'recipient-device',
        if (batch) 'acceptedSenderTransferIds': ['a'],
      });
      await tester.pump();
      await done;
      expect(controller.transfers.firstWhere((t) => t.id == 'a').status,
          'Failed (prepare)');
      expect(controller.transfers.firstWhere((t) => t.id == 'a').action,
          isNotNull);
      if (batch)
        expect(controller.transfers.firstWhere((t) => t.id == 'b').status,
            'Not selected');
      expect(orchestration.resolved, ['request']);
      await tester.pump(TransferProgressService.defaultTerminalRetention);
    });
  }
}
