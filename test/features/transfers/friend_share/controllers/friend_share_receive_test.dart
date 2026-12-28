import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
part 'friend_share_receive_test_helpers.dart';
part 'friend_share_receive_firebase_fakes.dart';

void main() {
  late _FakeFirebaseDatabase firebaseDatabase;
  late WebRTCManager webRTCManager;
  late TransferRequestService requestService;
  late _FakeFirebaseFunctions requestFunctions;
  late TransferProgressService progressService;
  late _FakeDeviceService deviceService;
  late _FakeAuthService authService;
  late _FakeFriendsService friendsService;
  late TransferTelemetryService telemetryService;
  late _FakeDirectTransferService directTransferService;
  late _FakeTransferRecoveryService recoveryService;
  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    firebaseDatabase = _FakeFirebaseDatabase();
    authService = _FakeAuthService(uid: 'recipient-1');
    requestFunctions = _FakeFirebaseFunctions();
    requestService = TransferRequestService(
      authService: authService,
      db: firebaseDatabase,
      firestore: _FakeFirebaseFirestore(),
      functions: requestFunctions,
      authGuard: ({bool requireVerifiedEmail = false}) async {},
    );
    progressService = TransferProgressService(db: firebaseDatabase);
    deviceService = _FakeDeviceService('device-1');
    friendsService = _FakeFriendsService();
    telemetryService = TransferTelemetryService();
    directTransferService = _FakeDirectTransferService();
    recoveryService = _FakeTransferRecoveryService();
    webRTCManager = WebRTCManager(
      auth: authService,
      db: firebaseDatabase,
    );
    Zap.put<TransferRecoveryService>(recoveryService);
  });
  FriendShareWorkflow buildController() => _buildController(
        webRTCManager: webRTCManager,
        requestService: requestService,
        progressService: progressService,
        deviceService: deviceService,
        authService: authService,
        friendsService: friendsService,
        telemetryService: telemetryService,
        directTransferService: directTransferService,
      );

  tearDown(() {
    webRTCManager.dispose();
    firebaseDatabase.dispose();
    Zap.closeAllSnackbars();
    if (Zap.isDialogOpen ?? false) {
      Zap.back(closeOverlays: true);
    }
    Zap.reset();
  });
  testWidgets(
    'accepts a single-file request with request-scoped admission and 45s progress timeout',
    (tester) async {
      await _pumpShell(tester);
      final controller = buildController();
      controller.onInit();
      addTearDown(controller.onClose);
      final request = _singleRequest();
      await controller.handleIncomingRequestAction(request, accept: true);
      Zap.closeAllSnackbars();
      expect(requestFunctions.respondCalls, hasLength(1));
      expect(requestFunctions.respondCalls.single.payload['requestId'],
          request.id);
      expect(requestFunctions.respondCalls.single.payload['acceptedDeviceId'],
          'device-1');
      expect(
          requestFunctions
              .respondCalls.single.payload['acceptedSenderTransferIds'],
          isEmpty);
      final acquired = _eventsFor(webRTCManager, 'transfer_admission_acquired');
      expect(acquired, hasLength(1));
      expect(acquired.single.data['context'], 'friend_receive:${request.id}');
      expect(acquired.single.data['transferId'], isNull);
      expect(controller.transfers, hasLength(1));
      expect(controller.transfers.single.id, request.senderTransferId);
      expect(controller.transfers.single.status, 'Waiting for sender…');
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);
      await tester.pump(const Duration(seconds: 119));
      expect(controller.transfers.single.status, 'Waiting for sender…');
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);
      await tester.pump(const Duration(seconds: 1));
      expect(controller.transfers.single.status, 'Transfer unavailable');
      // A late progress event must not revive the ended row.
      webRTCManager.debugNotifyProgress(request.senderTransferId!, 0.5);
      expect(controller.transfers.single.status, 'Transfer unavailable');
      final releases = _eventsFor(webRTCManager, 'transfer_admission_released');
      expect(releases, hasLength(1));
      expect(releases.single.data['previousContext'],
          'friend_receive:${request.id}');
      await tester.pump(TransferProgressService.defaultTerminalRetention);
    },
  );
  testWidgets(
    'sender completion cannot advance received bytes or release a batch slot',
    (tester) async {
      await _pumpShell(tester);
      final controller = buildController();
      controller.onInit();
      final request = _batchRequest();
      await controller.handleIncomingRequestAction(request, accept: true);
      Zap.closeAllSnackbars();
      expect(
          controller.transfers.map((transfer) => transfer.id),
          containsAll([
            'remote-a',
            'remote-b',
          ]));
      firebaseDatabase.emitProgressNode(
        senderUid: request.senderId!,
        transferId: 'remote-a',
        node: _progressNode(
          progress: 1.0,
          status: TransferProgressStatus.done,
        ),
      );
      await tester.pump();
      expect(
        controller.transfers
            .firstWhere((transfer) => transfer.id == 'remote-a')
            .status,
        'Receiving…',
      );
      expect(
        controller.transfers
            .firstWhere((transfer) => transfer.id == 'remote-b')
            .status,
        'Waiting for sender…',
      );
      expect(
          controller.transfers.firstWhere((t) => t.id == 'remote-a').progress,
          0);
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);
      firebaseDatabase.emitProgressNode(
        senderUid: request.senderId!,
        transferId: 'remote-b',
        node: _progressNode(
          progress: 1.0,
          status: TransferProgressStatus.done,
        ),
      );
      await tester.pump();
      expect(
        controller.transfers
            .firstWhere((transfer) => transfer.id == 'remote-b')
            .status,
        'Receiving…',
      );
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);
      await tester.pump(TransferProgressService.defaultTerminalRetention);
      controller.onClose();
    },
  );
  testWidgets(
    'releases the receive slot only after the final batch file is saved',
    (tester) async {
      await _pumpShell(tester);
      final controller = buildController();
      controller.onInit();
      addTearDown(controller.onClose);
      final request = _batchRequest();
      await controller.handleIncomingRequestAction(request, accept: true);
      Zap.closeAllSnackbars();
      await tester.pump();
      controller.debugTriggerFileReceived(
        'remote-a',
        '/storage/emulated/0/a.txt',
      );
      await tester.pump();
      expect(controller.transfers.firstWhere((t) => t.id == 'remote-a').status,
          'Completed');
      expect(controller.transfers.firstWhere((t) => t.id == 'remote-b').status,
          'Waiting for sender…');
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);
      if (Zap.isDialogOpen ?? false) {
        Zap.back();
        await tester.pump();
      }
      controller.debugTriggerFileReceived(
        'remote-b',
        '/storage/emulated/0/b.txt',
      );
      await tester.pump();
      final releases = _eventsFor(webRTCManager, 'transfer_admission_released');
      expect(releases, hasLength(1));
      expect(releases.single.data['previousContext'],
          'friend_receive:${request.id}');
      if (Zap.isDialogOpen ?? false) {
        Zap.back();
        await tester.pump();
      }
      await tester.pump(TransferProgressService.defaultTerminalRetention);
    },
  );
  testWidgets(
    'releases the request-scoped admission when accepting fails',
    (tester) async {
      await _pumpShell(tester);
      requestFunctions.failRespondCalls = true;
      final controller = buildController();
      controller.onInit();
      addTearDown(controller.onClose);
      final request = _singleRequest(id: 'request-failure');
      await controller.handleIncomingRequestAction(request, accept: true);
      Zap.closeAllSnackbars();
      expect(requestFunctions.respondCalls, isEmpty);
      final releases = _eventsFor(webRTCManager, 'transfer_admission_released');
      expect(releases, hasLength(1));
      expect(releases.single.data['previousContext'],
          'friend_receive:${request.id}');
    },
  );
  testWidgets(
    'defers notification accept when WebRTC signaling is not ready',
    (tester) async {
      await _pumpShell(tester);
      final unreadyWebRTCManager = WebRTCManager(
        auth: _FakeSignedOutAuthService(),
        db: firebaseDatabase,
      );
      addTearDown(unreadyWebRTCManager.dispose);
      final controller = _buildController(
        webRTCManager: unreadyWebRTCManager,
        requestService: requestService,
        progressService: progressService,
        deviceService: deviceService,
        authService: authService,
        friendsService: friendsService,
        telemetryService: telemetryService,
        directTransferService: directTransferService,
      );
      controller.onInit();
      addTearDown(controller.onClose);
      final request = _singleRequest(id: 'request-notification-race');

      final accepted = controller.handleIncomingRequestAction(
        request,
        accept: true,
        allowUiFeedback: false,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(await accepted, isFalse);
      expect(requestFunctions.respondCalls, isEmpty);
      final releases =
          _eventsFor(unreadyWebRTCManager, 'transfer_admission_released');
      expect(releases, hasLength(1));
      expect(releases.single.data['previousContext'],
          'friend_receive:${request.id}');
    },
  );
  testWidgets(
    'a notification accept never lets a risky file in without the dialog',
    (tester) async {
      await _pumpShell(tester);
      final controller = buildController();
      controller.onInit();
      addTearDown(controller.onClose);
      final accepted = await controller.handleIncomingRequestAction(
        _singleRequest(id: 'request-risky', fileName: 'setup.exe'),
        accept: true,
        allowUiFeedback: false,
      );
      expect(accepted, isFalse);
      expect(requestFunctions.respondCalls, isEmpty);
    },
  );
  testWidgets(
    'an event for an unknown transfer leaves other rows alone',
    (tester) async {
      await _pumpShell(tester);
      final controller = buildController();
      controller.onInit();
      final request = _singleRequest(id: 'request-foreign');
      await controller.handleIncomingRequestAction(request, accept: true);
      Zap.closeAllSnackbars();
      controller.debugTriggerFileReceived('someone-else', '/tmp/other.txt');
      await tester.pump();
      expect(controller.transfers.single.status, 'Waiting for sender…');
      expect(controller.transfers.single.targetLabel, 'Sender (#sende)');
      await tester.pump(TransferProgressService.defaultTerminalRetention);
      await tester.pump(TransferProgressService.defaultTerminalRetention);
      controller.onClose();
    },
  );
  testWidgets(
    'sender finalization waits for local bytes before marking completion',
    (tester) async {
      await _pumpShell(tester);
      final controller = buildController();
      controller.onInit();
      final request = _singleRequest(id: 'req-finish');
      await controller.handleIncomingRequestAction(request, accept: true);
      Zap.closeAllSnackbars();
      final id = controller.transfers.single.id;
      firebaseDatabase.emitProgressNode(
        senderUid: request.senderId!,
        transferId: id,
        node: _progressNode(progress: 1.0, status: TransferProgressStatus.done),
      );
      await tester.pump();
      expect(controller.transfers.single.status, 'Receiving…');
      expect(controller.transfers.single.progress, 0);
      expect(controller.transfers.single.phase, TransferUiPhase.transferring);
      firebaseDatabase.emitProgressMap(
        senderUid: request.senderId!,
        transferId: id,
        data: {
          'fileName': 'single.txt',
          'fileSize': 12,
          'recipientUid': 'recipient-1',
          'progress': 1.0,
          'status': TransferProgressStatus.done,
          'stage': TransferRuntimeStage.completed,
        },
      );
      await tester.pump();
      expect(controller.transfers.single.status, 'Completed');
      expect(controller.transfers.single.phase, TransferUiPhase.completed);
      await tester.pump(TransferProgressService.defaultTerminalRetention);
      controller.onClose();
    },
  );
}
