part of 'remote_share_request_lifecycle_test.dart';

class _RecordingDatabase extends Fake implements FirebaseDatabase {
  final refs = <String, _RecordingRef>{};

  @override
  DatabaseReference ref([String? path]) =>
      refs.putIfAbsent(path ?? '', () => _RecordingRef());

  void dispose() => refs.clear();
}

class _RecordingRef implements DatabaseReference {
  final _events = StreamController<DatabaseEvent>.broadcast(sync: true);
  final updates = <Map<String, Object?>>[];

  void emit(Map<String, dynamic> value) =>
      _events.add(RequestEvent(RequestSnapshot(value)));
  void fail(Object error) => _events.addError(error);
  @override
  Stream<DatabaseEvent> get onValue => _events.stream;

  @override
  Stream<DatabaseEvent> get onChildAdded => const Stream<DatabaseEvent>.empty();

  @override
  Future<void> set(Object? value) async {}

  @override
  Future<void> update(Map<String, Object?> value) async => updates.add(value);

  @override
  Future<void> remove() async {}

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubFriendsService extends FriendsService {
  _StubFriendsService()
      : super(
          firestore: _FakeFirebaseFirestore(),
          rtdb: _StubFbDatabase(),
          auth: _OfflineFbAuth(),
          localDb: _FakeAppDatabase(),
          cipher: _FakeCipher(),
        );

  final roster = <Friend>[
    Friend(
      id: 'row-1',
      userId: 'sender-1',
      friendUserId: 'friend-1',
      friendEmail: 'ann@example.com',
      friendDisplayName: '',
      addedAt: DateTime.now(),
    ),
  ];

  @override
  AppSignalList<Friend> get friends => roster.signal;
}

class _StubDirectTransferService extends Fake
    implements DirectTransferService {}

class _StubOrchestration extends Fake implements TransferOrchestrationService {
  Object? error;
  final resolved = <String>[];
  @override
  Future<TransferRequestDispatchResult> ensureFriendRequest({
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String? senderTransferId,
    List<TransferRequestFile>? files,
    required Future<void> Function(String requestId) sendNudge,
  }) async {
    if (error != null) throw error!;
    return const TransferRequestDispatchResult(
        requestId: 'request', reusedExisting: false);
  }

  @override
  Future<bool> sendDeviceNudgeIfNeeded({
    required String recipientUid,
    required String recipientDeviceId,
    required String fileName,
    required Future<void> Function() send,
  }) async =>
      false;

  @override
  void markRequestResolved(String requestId) {
    resolved.add(requestId);
  }
}

class _StubSessionService extends Fake implements TransferSessionService {
  @override
  Future<void> keepAliveActiveSession(String transferId) async {}

  @override
  void clearKeepAliveState(String transferId) {}
}

class _StubDeviceService extends Fake implements DeviceService {
  _StubDeviceService(this._deviceId);
  String? _deviceId;

  @override
  String? get currentDeviceId => _deviceId;
}

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({required String uid}) : _user = _FakeUser(uid);
  final User _user;
  @override
  User? get currentUser => _user;
  @override
  bool get hasVerifiedSession => true;
}

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;
  @override
  String get uid => _uid;
  @override
  bool get isAnonymous => false;
}

/// Signed-out FirebaseAuth so friends-service lifecycle extensions no-op.
class _OfflineFbAuth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

class _StubFbDatabase extends Fake implements FirebaseDatabase {}

class _FakeAppDatabase extends Fake implements AppDatabase {}

class _FakeCipher extends Fake implements SensitiveDataCipherService {}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {}

class _FakeFirebaseFunctions extends RequestFunctions {}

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

const _webrtcChannel = MethodChannel('FlutterWebRTC.Method');
const _cloudFunctionsChannel = MethodChannel('cloud_functions');
const _pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
const _coreChannelName =
    'dev.flutter.pigeon.firebase_core_platform_interface.FirebaseCoreHostApi.initializeCore';

/// Mirrors the private pigeon codec so the initializeCore mock reply can
/// carry the typed [CoreInitializeResponse] objects the API casts to.
class _TestPigeonCodec extends StandardMessageCodec {
  @override
  void writeValue(WriteBuffer buffer, Object? value) {
    if (value is CoreFirebaseOptions) {
      buffer.putUint8(129);
      writeValue(buffer, value.encode());
    } else if (value is CoreInitializeResponse) {
      buffer.putUint8(130);
      writeValue(buffer, value.encode());
    } else {
      super.writeValue(buffer, value);
    }
  }
}

void _registerTransientMocks() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_webrtcChannel, (call) async {
    switch (call.method) {
      case 'createPeerConnection':
        return <String, dynamic>{'peerConnectionId': 'probe-pc'};
      case 'peerConnectionClose':
        return null;
    }
    return null;
  });
  messenger.setMockMethodCallHandler(_cloudFunctionsChannel, (call) async {
    return <String, dynamic>{'data': null};
  });
  messenger.setMockMethodCallHandler(_pathProviderChannel, (call) async {
    if (call.method == 'getApplicationDocumentsDirectory') {
      return Directory.systemTemp.path;
    }
    return null;
  });
}

class _Runtime extends Fake implements FriendShareRuntimeService {
  @override
  bool get isControllerAvailable => false;
}
