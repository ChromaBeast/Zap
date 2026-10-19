import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import '../../../../shared/get_storage_test_support.dart';

void main() {
  late _FakeFirebaseDatabase firebaseDatabase;
  late WebRTCManager webRTCManager;
  late TransferRequestService requestService;
  late FriendShareWorkflow controller;

  setUp(() async {
    await initTestStorage('friend_share_queue');
    Zap.reset();
    Zap.testMode = true;
    firebaseDatabase = _FakeFirebaseDatabase();
    final authService = _FakeAuthService(uid: 'sender-1');
    requestService = TransferRequestService(
      authService: authService,
      db: firebaseDatabase,
      firestore: _FakeFirebaseFirestore(),
      functions: _FakeFirebaseFunctions(),
      authGuard: ({bool requireVerifiedEmail = false}) async {},
    );
    final progressService = TransferProgressService(db: firebaseDatabase);
    webRTCManager = WebRTCManager(auth: authService, db: firebaseDatabase);
    Zap.put<TransferOrchestrationService>(_FakeOrchestrationService());
    controller = FriendShareWorkflow(
      webRTCManager: webRTCManager,
      requestService: requestService,
      progressService: progressService,
      deviceService: _FakeDeviceService(),
      authService: authService,
      friendsService: _FakeFriendsService(),
      telemetry: TransferTelemetryService(),
      directTransferService: _FakeDirectTransferService(),
    );
  });

  tearDown(() {
    controller.onClose();
    webRTCManager.dispose();
    firebaseDatabase.dispose();
    Zap.reset();
  });

  ShareableFile file(String name) => ShareableFile(name: name, size: 128);

  test('an empty batch is ignored entirely', () async {
    await controller.queueSendBatch(const [], 'friend-1');

    expect(controller.transfers, isEmpty);
  });

  test('rate-limited friend gets immediate limited rows instead of queued work',
      () async {
    requestService.markRateLimited('friend-1');

    await controller.queueSendToFriend(file('a.txt'), 'friend-1');

    expect(controller.transfers, hasLength(1));
    final row = controller.transfers.single;
    expect(row.status, startsWith('Rate limited'));
    expect(row.detail, startsWith('Retry in'));
    expect(row.phase, TransferUiPhase.failed);
    expect(row.actionLabel, isNull);
  });

  test('a drained job that cannot start fails with a retry action', () async {
    final done = controller.queueSendToFriend(file('a.txt'), 'friend-1');

    expect(controller.transfers, hasLength(1));
    final row = controller.transfers.single;
    expect(row.fileName, 'a.txt');
    expect(row.isDownload, isFalse);
    expect(row.targetLabel, 'friend-1');

    await done;

    final failed = controller.transfers.single;
    expect(failed.status, 'Failed (prepare)');
    expect(failed.phase, TransferUiPhase.failed);
    expect(failed.detail, contains('could not start'));
    expect(failed.queuePosition, 0);
    expect(failed.actionLabel, 'Retry');
  });

  test('every queued job eventually completes its returned future', () async {
    final first =
        controller.queueSendBatch([file('a.txt'), file('b.txt')], 'friend-1');
    final second = controller.queueSendToFriend(file('c.txt'), 'friend-2');

    await first;
    await second;

    final names = controller.transfers.map((row) => row.fileName).toSet();
    expect(names, {'a.txt', 'b.txt', 'c.txt'});
    for (final row in controller.transfers) {
      expect(row.status, 'Failed (prepare)');
      expect(row.phase, TransferUiPhase.failed);
      expect(row.queuePosition, 0);
      expect(row.actionLabel, 'Retry');
    }
  });

  test('batch jobs carry their batch position metadata', () async {
    await controller.queueSendBatch(
      [file('a.txt'), file('b.txt')],
      'friend-1',
      friendName: 'Ann',
    );

    final rows = controller.transfers.toList();
    expect(rows, hasLength(2));
    expect(rows[0].batchIndex, 1);
    expect(rows[0].batchCount, 2);
    expect(rows[1].batchIndex, 2);
    expect(rows[1].batchCount, 2);
    expect(rows[0].targetLabel, 'Ann');
  });

  test('a later send to the same friend drains after the first job finishes',
      () async {
    await controller.queueSendToFriend(file('first.txt'), 'friend-1');
    await controller.queueSendToFriend(file('second.txt'), 'friend-1');

    expect(controller.transfers, hasLength(2));
    for (final row in controller.transfers) {
      expect(row.status, 'Failed (prepare)');
      expect(row.phase.isTerminal, isTrue);
      expect(row.queuePosition, 0);
      expect(row.actionLabel, 'Retry');
    }
  });

  test('queued transfer can be cancelled before its turn', () async {
    final first = controller.queueSendToFriend(file('a.txt'), 'friend-1');
    final second = controller.queueSendToFriend(file('b.txt'), 'friend-1');

    final queuedRows = controller.transfers.toList();
    expect(queuedRows, hasLength(2));
    final victim = queuedRows.firstWhere((row) => row.fileName == 'b.txt');
    expect(victim.status, 'Queued');
    expect(victim.actionLabel, 'Cancel');
    expect(victim.queuePosition, greaterThan(0));

    victim.action!();

    final cancelled =
        controller.transfers.firstWhere((row) => row.fileName == 'b.txt');
    expect(cancelled.status, 'Cancelled');
    expect(cancelled.detail, 'Removed from queue');
    expect(cancelled.phase, TransferUiPhase.cancelled);
    expect(cancelled.actionLabel, isNull);

    await first;
    await second;

    final survivor =
        controller.transfers.firstWhere((row) => row.fileName == 'a.txt');
    expect(survivor.status, 'Failed (prepare)');
    expect(survivor.phase, TransferUiPhase.failed);
  });
}

class _FakeFirebaseDatabase extends Fake implements FirebaseDatabase {
  final Map<String, DatabaseReference> _refs = {};

  @override
  DatabaseReference ref([String? path]) {
    return _refs.putIfAbsent(path ?? '', _FakeDatabaseReference.new);
  }

  void dispose() {
    _refs.clear();
  }
}

class _FakeDatabaseReference implements DatabaseReference {
  @override
  Stream<DatabaseEvent> get onValue => const Stream<DatabaseEvent>.empty();

  @override
  Stream<DatabaseEvent> get onChildAdded => const Stream<DatabaseEvent>.empty();

  @override
  Future<void> update(Map<String, Object?> value) async {}

  @override
  Future<void> remove() async {}

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {}

class _FakeFirebaseFunctions extends Fake implements FirebaseFunctions {}

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({required String uid}) : _user = _FakeUser(uid);
  final User _user;
  @override
  User? get currentUser => _user;
}

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;
  @override
  String get uid => _uid;
}

class _FakeDeviceService extends Fake implements DeviceService {}

class _FakeFriendsService extends Fake implements FriendsService {}

class _FakeDirectTransferService extends Fake
    implements DirectTransferService {}

class _FakeOrchestrationService extends Fake
    implements TransferOrchestrationService {
  @override
  void onInit() {}

  @override
  void onClose() {}
}
