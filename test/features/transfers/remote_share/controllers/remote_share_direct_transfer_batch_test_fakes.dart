part of 'remote_share_direct_transfer_batch_test.dart';

// Offline stand-ins for the remote-share batch tests.
//
// _ScriptedDirectTransferService extends the REAL DirectTransferService
// (retain/close/warm-connection run for real against an offline manager) and
// scripts only connectToTarget. TransferOrchestrationService declines nudges
// so the SocialNudge callable never runs; TransferTelemetryService records
// start/event/end calls because the real service only exposes completed-
// transfer metrics publicly; TransferSessionService keep-alive bookkeeping
// becomes a no-op. Firebase and FriendsService follow the fakes from
// friend_share_receive_test.dart.

class _RecordingDatabase extends Fake implements FirebaseDatabase {
  final refs = <String, _RecordingRef>{};
  final setPaths = <String>[];
  final updatePaths = <String>[];

  @override
  DatabaseReference ref([String? path]) =>
      refs.putIfAbsent(path ?? '', () => _RecordingRef(this, path ?? ''));

  void dispose() => refs.clear();
}

class _RecordingRef implements DatabaseReference {
  _RecordingRef(this._db, this.path);

  final _RecordingDatabase _db;
  @override
  final String path;
  final _events = StreamController<DatabaseEvent>.broadcast(sync: true);

  @override
  Stream<DatabaseEvent> get onValue => _events.stream;

  @override
  Stream<DatabaseEvent> get onChildAdded => const Stream<DatabaseEvent>.empty();

  @override
  Future<void> set(Object? value) async {
    _db.setPaths.add(path);
  }

  @override
  Future<void> update(Map<String, Object?> value) async {
    _db.updatePaths.add(path);
  }

  @override
  Future<void> remove() async {}

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

typedef _RecordedEvent = (
  String transferId,
  String step,
  Map<String, dynamic>? data
);

/// Records start/event/end calls so tests can assert per-step payloads.
class _RecordingTelemetry extends Fake implements TransferTelemetryService {
  final recordedEvents = <_RecordedEvent>[];

  @override
  void start(
    String transferId, {
    String? type,
    Map<String, dynamic>? context,
  }) {}

  @override
  void event(
    String transferId,
    String step, {
    Map<String, dynamic>? data,
  }) {
    recordedEvents.add((transferId, step, data));
  }

  @override
  void end(String transferId, String step, {Map<String, dynamic>? data}) {}
}

class _ScriptedDirectTransferService extends DirectTransferService {
  _ScriptedDirectTransferService({
    required AuthService authService,
    required DeviceService deviceService,
    required TransferSessionReservationService sessionReservationService,
    required WebRTCManager webRTCManager,
  }) : super(
          authService: authService,
          deviceService: deviceService,
          sessionReservationService: sessionReservationService,
          webRTCManager: webRTCManager,
          transportOverrideService: _StubTransportOverrideService(),
        );

  int connectCount = 0;
  Object? connectError;
  List<String> statusSequence = [];
  bool connectionSameLocalNetwork = false;
  final targets = <DirectTransferTarget>[];

  // connectToTarget is the only seam that is a genuine instance member; the
  // rest of the service (retain/close) runs for real against an offline
  // WebRTCManager, which keeps the warm-connection handoff honest.
  @override
  Future<DirectTransferConnection> connectToTarget({
    required DirectTransferTarget target,
    required DirectTransferStatusCallback onStatus,
    DirectTransferEventCallback? onEvent,
    bool allowLan = true,
  }) async {
    connectCount += 1;
    targets.add(target);
    if (connectError != null) throw connectError!;
    for (final status in statusSequence) {
      onStatus(status);
    }
    // The real service emits this once its session is registered; replaying it
    // lets the workflow bind the outgoing transfer inside the REAL manager.
    onEvent?.call('session_created', data: {'sessionId': 'session-1'});
    return DirectTransferConnection(
      sessionId: 'session-1',
      sameLocalNetwork: connectionSameLocalNetwork,
      allowPrivateHostCandidates: true,
      effectivePreference: WebRTCTransportPreference.preferDirect,
      connectionProfile: WebRTCConnectionProfile.balanced,
      sessionResult: const TransferSessionCreateResult(transferId: 'session-1'),
      routeKind: 'lan',
      connectionSubtype: 'webrtc-lan',
      fallbackUsed: false,
      fallbackChain: const <String>[],
      setupLatencyMs: 5,
    );
  }
}

class _StubReservationService extends Fake
    implements TransferSessionReservationService {}

class _StubTransportOverrideService extends Fake
    implements TransferTransportOverrideService {
  @override
  TransferTransportOverride get overrideMode => TransferTransportOverride.auto;
}

class _StubOrchestration extends Fake implements TransferOrchestrationService {
  final nudgeFileNames = <String>[];

  @override
  Future<bool> sendDeviceNudgeIfNeeded({
    required String recipientUid,
    required String recipientDeviceId,
    required String fileName,
    required Future<void> Function() send,
  }) async {
    nudgeFileNames.add(fileName);
    return false;
  }

  @override
  void markRequestResolved(String requestId) {}
}

class _StubSessionService extends Fake implements TransferSessionService {
  @override
  Future<void> keepAliveActiveSession(String transferId) async {}

  @override
  void clearKeepAliveState(String transferId) {}
}

class _FakeDeviceService extends Fake implements DeviceService {
  _FakeDeviceService(this._deviceId);
  final String _deviceId;
  bool sameLocalNetwork = false;

  @override
  String? get currentDeviceId => _deviceId;

  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => sameLocalNetwork;
}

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

class _EmptyFriendsService extends Fake implements FriendsService {}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {}

class _FakeFirebaseFunctions extends Fake implements FirebaseFunctions {}

class _FakeRecoveryService extends AppResource
    implements TransferRecoveryService {
  @override
  Future<void> flush() async {}
  final AppSignalList<TransferRecoveryJob> _jobs =
      <TransferRecoveryJob>[].signal;

  @override
  AppSignalList<TransferRecoveryJob> get jobs => _jobs;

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

const _cancelledConnectError = WebRTCTransferCancelledException(
  WebRTCTransferFinalization(
    transferId: 'scripted',
    status: 'cancelled',
    actor: 'receiver',
    reason: 'receiver-hangup',
  ),
);
