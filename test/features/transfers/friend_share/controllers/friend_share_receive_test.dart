import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/shared/services/device/device_service.dart';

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
    Get.reset();
    Get.testMode = true;

    firebaseDatabase = _FakeFirebaseDatabase();
    authService = _FakeAuthService(uid: 'recipient-1');
    requestFunctions = _FakeFirebaseFunctions();
    requestService = TransferRequestService(
      authService: authService,
      db: firebaseDatabase,
      firestore: _FakeFirebaseFirestore(),
      functions: requestFunctions,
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

    Get.put<TransferRecoveryService>(recoveryService);
  });

  tearDown(() {
    webRTCManager.dispose();
    firebaseDatabase.dispose();
    Get.closeAllSnackbars();
    if (Get.isDialogOpen ?? false) {
      Get.back(closeOverlays: true);
    }
    Get.reset();
  });

  testWidgets(
    'accepts a single-file request with request-scoped admission and 45s progress timeout',
    (tester) async {
      await _pumpShell(tester);
      final controller = _buildController(
        webRTCManager: webRTCManager,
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

      final request = _singleRequest();
      await controller.handleIncomingRequestAction(request, accept: true);
      Get.closeAllSnackbars();

      expect(requestFunctions.respondCalls, hasLength(1));
      expect(requestFunctions.respondCalls.single.payload['requestId'],
          request.id);
      expect(
        requestFunctions.respondCalls.single.payload['acceptedDeviceId'],
        'device-1',
      );
      expect(
        requestFunctions
            .respondCalls.single.payload['acceptedSenderTransferIds'],
        isEmpty,
      );

      final acquired = _eventsFor(webRTCManager, 'transfer_admission_acquired');
      expect(acquired, hasLength(1));
      expect(acquired.single.data['context'], 'friend_receive:${request.id}');
      expect(acquired.single.data['transferId'], isNull);

      expect(controller.transfers, hasLength(1));
      expect(controller.transfers.single.id, request.senderTransferId);
      expect(controller.transfers.single.status, 'Waiting for sender...');
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);

      await tester.pump(const Duration(seconds: 44));
      expect(controller.transfers.single.status, 'Waiting for sender...');
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);

      await tester.pump(const Duration(seconds: 1));
      expect(controller.transfers.single.status, 'Transfer unavailable');
      final releases = _eventsFor(webRTCManager, 'transfer_admission_released');
      expect(releases, hasLength(1));
      expect(
        releases.single.data['previousContext'],
        'friend_receive:${request.id}',
      );
      await tester.pump(TransferProgressService.defaultTerminalRetention);
    },
  );

  testWidgets(
    'keeps the receive slot while batch files are still finalizing locally',
    (tester) async {
      await _pumpShell(tester);
      final controller = _buildController(
        webRTCManager: webRTCManager,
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

      final request = _batchRequest();
      await controller.handleIncomingRequestAction(request, accept: true);
      Get.closeAllSnackbars();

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
        'Finalizing...',
      );
      expect(
        controller.transfers
            .firstWhere((transfer) => transfer.id == 'remote-b')
            .status,
        'Waiting for sender...',
      );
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
        'Finalizing...',
      );
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);
      await tester.pump(TransferProgressService.defaultTerminalRetention);
    },
  );

  testWidgets(
    'releases the receive slot only after the final batch file is saved',
    (tester) async {
      await _pumpShell(tester);
      final controller = _buildController(
        webRTCManager: webRTCManager,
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

      final request = _batchRequest();
      await controller.handleIncomingRequestAction(request, accept: true);
      Get.closeAllSnackbars();
      await tester.pump();

      controller.debugTriggerFileReceived(
        'remote-a',
        '/storage/emulated/0/a.txt',
      );
      await tester.pump();
      expect(
        controller.transfers
            .firstWhere((transfer) => transfer.id == 'remote-a')
            .status,
        'Completed',
      );
      expect(
        controller.transfers
            .firstWhere((transfer) => transfer.id == 'remote-b')
            .status,
        'Waiting for sender...',
      );
      expect(_eventsFor(webRTCManager, 'transfer_admission_released'), isEmpty);
      if (Get.isDialogOpen ?? false) {
        Get.back();
        await tester.pump();
      }

      controller.debugTriggerFileReceived(
        'remote-b',
        '/storage/emulated/0/b.txt',
      );
      await tester.pump();
      final releases = _eventsFor(webRTCManager, 'transfer_admission_released');
      expect(releases, hasLength(1));
      expect(
        releases.single.data['previousContext'],
        'friend_receive:${request.id}',
      );
      if (Get.isDialogOpen ?? false) {
        Get.back();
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
      final controller = _buildController(
        webRTCManager: webRTCManager,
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

      final request = _singleRequest(id: 'request-failure');
      await controller.handleIncomingRequestAction(request, accept: true);
      Get.closeAllSnackbars();

      expect(requestFunctions.respondCalls, isEmpty);
      final releases = _eventsFor(webRTCManager, 'transfer_admission_released');
      expect(releases, hasLength(1));
      expect(
        releases.single.data['previousContext'],
        'friend_receive:${request.id}',
      );
    },
  );
}

FriendShareController _buildController({
  required WebRTCManager webRTCManager,
  required TransferRequestService requestService,
  required TransferProgressService progressService,
  required DeviceService deviceService,
  required AuthService authService,
  required FriendsService friendsService,
  required TransferTelemetryService telemetryService,
  required DirectTransferService directTransferService,
}) {
  return FriendShareController(
    webRTCManager: webRTCManager,
    requestService: requestService,
    progressService: progressService,
    deviceService: deviceService,
    authService: authService,
    friendsService: friendsService,
    telemetry: telemetryService,
    directTransferService: directTransferService,
  );
}

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(
    const GetMaterialApp(
      home: Scaffold(
        body: SizedBox.shrink(),
      ),
    ),
  );
  await tester.pump();
}

TransferRequest _singleRequest({String id = 'request-single'}) {
  return TransferRequest(
    id: id,
    status: TransferRequestStatus.pending,
    senderId: 'sender-1',
    senderName: 'Sender',
    recipientUid: 'recipient-1',
    fileName: 'single.txt',
    fileSize: 12,
    totalSize: 12,
    timestamp: 1,
    senderTransferId: 'remote-single',
    acceptedDeviceId: null,
    acceptedSenderTransferIds: const <String>[],
    files: const <TransferRequestFile>[],
    raw: const <String, dynamic>{},
  );
}

TransferRequest _batchRequest() {
  return TransferRequest(
    id: 'request-batch',
    status: TransferRequestStatus.pending,
    senderId: 'sender-1',
    senderName: 'Sender',
    recipientUid: 'recipient-1',
    fileName: 'batch.txt',
    fileSize: 30,
    totalSize: 30,
    timestamp: 1,
    senderTransferId: null,
    acceptedDeviceId: null,
    acceptedSenderTransferIds: const <String>[],
    files: const [
      TransferRequestFile(
        fileName: 'first.txt',
        fileSize: 10,
        senderTransferId: 'remote-a',
      ),
      TransferRequestFile(
        fileName: 'second.txt',
        fileSize: 20,
        senderTransferId: 'remote-b',
      ),
    ],
    raw: const <String, dynamic>{},
  );
}

List<WebRTCDebugEvent> _eventsFor(WebRTCManager manager, String stage) {
  return manager.debugEvents
      .where((event) => event.stage == stage)
      .toList(growable: false);
}

class _FakeDeviceService extends Fake implements DeviceService {
  _FakeDeviceService(this._deviceId);

  final String _deviceId;

  @override
  String? get currentDeviceId => _deviceId;
}

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({required String uid}) : _currentUser = _FakeUser(uid);

  final User _currentUser;

  @override
  User? get currentUser => _currentUser;
}

class _FakeFriendsService extends Fake implements FriendsService {}

class _FakeDirectTransferService extends Fake
    implements DirectTransferService {}

class _FakeTransferRecoveryService extends GetxService
    implements TransferRecoveryService {
  final RxList<TransferRecoveryJob> _jobs = <TransferRecoveryJob>[].obs;

  @override
  RxList<TransferRecoveryJob> get jobs => _jobs;

  @override
  List<TransferRecoveryJob> jobsForKind(TransferRecoveryKind kind) {
    return _jobs.where((job) => job.kind == kind).toList(growable: false);
  }

  @override
  TransferRecoveryJob? jobForTransferId(String transferId) {
    for (final job in _jobs) {
      for (final file in job.files) {
        if (file.transferId == transferId) {
          return job;
        }
      }
    }
    return null;
  }

  @override
  void upsertJob(TransferRecoveryJob job) {
    final index = _jobs.indexWhere((item) => item.jobId == job.jobId);
    if (index == -1) {
      _jobs.add(job);
    } else {
      _jobs[index] = job;
    }
  }

  @override
  void removeJob(String jobId) {
    _jobs.removeWhere((job) => job.jobId == jobId);
  }

  @override
  void removeTransferIds(Iterable<String> transferIds) {
    final ids = transferIds.toSet();
    if (ids.isEmpty) return;
    _jobs.assignAll(
      _jobs
          .map((job) => job.removeTransferIds(ids))
          .where((job) => !job.isEmpty)
          .toList(growable: false),
    );
  }

  @override
  void updateJob(
    String jobId, {
    String? status,
    String? detail,
    List<TransferRecoveryFile>? files,
    Map<String, dynamic>? metadata,
  }) {
    final index = _jobs.indexWhere((job) => job.jobId == jobId);
    if (index == -1) return;
    _jobs[index] = _jobs[index].copyWith(
      status: status,
      detail: detail,
      files: files,
      metadata: metadata,
      updatedAt: DateTime.now(),
    );
  }
}

class _FakeFirebaseDatabase extends Fake implements FirebaseDatabase {
  final Map<String, _FakeDatabaseReference> _refs = {};

  @override
  DatabaseReference ref([String? path]) {
    return _refs.putIfAbsent(
      path ?? '',
      _FakeDatabaseReference.new,
    );
  }

  void emitProgressNode({
    required String senderUid,
    required String transferId,
    required TransferProgressNode? node,
  }) {
    final path = 'transfers/$senderUid/$transferId';
    final ref = _refs.putIfAbsent(path, _FakeDatabaseReference.new);
    ref.emit(node?.toJson());
  }

  void dispose() {
    for (final ref in _refs.values) {
      ref.dispose();
    }
    _refs.clear();
  }
}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {}

class _FakeFirebaseFunctions extends Fake implements FirebaseFunctions {
  final respondCalls = <_RecordedCallableCall>[];
  bool failRespondCalls = false;

  @override
  HttpsCallable httpsCallable(
    String name, {
    HttpsCallableOptions? options,
  }) {
    return _FakeHttpsCallable(
      onCall: (parameters) async {
        if (name == 'RespondTransferRequest') {
          if (failRespondCalls) {
            throw FirebaseFunctionsException(
              code: 'permission-denied',
              message: 'boom',
            );
          }
          respondCalls.add(
            _RecordedCallableCall(
              name: name,
              payload: Map<String, dynamic>.from(
                parameters as Map<Object?, Object?>,
              ),
            ),
          );
        }
        return _FakeHttpsCallableResult<Object?>(null);
      },
    );
  }
}

class _FakeHttpsCallable extends Fake implements HttpsCallable {
  _FakeHttpsCallable({required this.onCall});

  final Future<HttpsCallableResult<Object?>> Function(Object? parameters)
      onCall;

  @override
  Future<HttpsCallableResult<T>> call<T>([Object? parameters]) async {
    final result = await onCall(parameters);
    return _FakeHttpsCallableResult<T>(result.data as T);
  }
}

class _FakeHttpsCallableResult<T> implements HttpsCallableResult<T> {
  _FakeHttpsCallableResult(this.data);

  @override
  final T data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordedCallableCall {
  _RecordedCallableCall({
    required this.name,
    required this.payload,
  });

  final String name;
  final Map<String, dynamic> payload;
}

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);

  final String _uid;

  @override
  String get uid => _uid;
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

class _FakeDatabaseReference implements DatabaseReference {
  _FakeDatabaseReference()
      : _events = StreamController<DatabaseEvent>.broadcast(sync: true);

  final StreamController<DatabaseEvent> _events;

  @override
  Stream<DatabaseEvent> get onValue => _events.stream;

  void emit(Object? value) {
    _events.add(_FakeDatabaseEvent(
      snapshot: _FakeDatabaseSnapshot(value: value),
    ));
  }

  void dispose() {
    _events.close();
  }

  @override
  Future<void> update(Map<String, Object?> value) async {}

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
