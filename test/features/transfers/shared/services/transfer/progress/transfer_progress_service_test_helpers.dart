part of 'transfer_progress_service_test.dart';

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

class _TransferProgressWatchHarness {
  _TransferProgressWatchHarness({
    required this.service,
    required this.ref,
  }) {
    ref.events = _events;
  }

  final TransferProgressService service;
  final _FakeDatabaseReference ref;
  final _events = StreamController<DatabaseEvent>.broadcast(sync: true);
  final progressValues = <double>[];
  final statusValues = <String>[];
  final reportedErrors = <Object>[];
  TransferProgressWatchHandle? handle;

  void watch({required Duration timeout}) {
    handle = service.watchProgress(
      senderUid: 'sender-1',
      transferId: 'transfer-1',
      onProgress: progressValues.add,
      onStatus: statusValues.add,
      onError: reportedErrors.add,
      timeout: timeout,
    );
  }

  void emit(TransferProgressNode? node) {
    _events.add(_FakeDatabaseEvent(
      snapshot: _FakeDatabaseSnapshot(
        value: node == null
            ? null
            : TransferRuntimeSnapshot(
                fileName: node.fileName,
                fileSize: node.fileSize,
                recipientUid: node.recipientUid,
                progress: node.progress,
                status: node.status,
                stage: node.status == TransferProgressStatus.done
                    ? TransferRuntimeStage.finalizing
                    : node.status == TransferProgressStatus.cancelled
                        ? TransferRuntimeStage.cancelled
                        : TransferRuntimeStage.transferring,
                startedAt: node.startedAt,
                updatedAt: null,
                bytesTransferred: 0,
                totalBytes: node.fileSize,
                senderState: TransferRuntimeEndpointState.transferring,
                receiverState: TransferRuntimeEndpointState.pending,
              ).toJson(),
      ),
    ));
  }

  void emitError(Object error) {
    _events.addError(error);
  }

  void dispose() {
    unawaited(handle?.cancel() ?? Future<void>.value());
    _events.close();
  }
}

class _FakeFirebaseDatabase implements FirebaseDatabase {
  _FakeFirebaseDatabase({required _FakeDatabaseReference ref}) : _ref = ref;

  final _FakeDatabaseReference _ref;

  @override
  DatabaseReference ref([String? path]) => _ref;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDatabaseReference implements DatabaseReference {
  StreamController<DatabaseEvent>? events;

  @override
  Stream<DatabaseEvent> get onValue => events!.stream;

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

class _WriteTrackingFirebaseDatabase implements FirebaseDatabase {
  final writes = <String, Map<String, Object?>>{};

  @override
  DatabaseReference ref([String? path]) {
    return _WriteTrackingDatabaseReference(
      path: path ?? '',
      writes: writes,
    );
  }

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WriteTrackingDatabaseReference implements DatabaseReference {
  _WriteTrackingDatabaseReference({
    required this.path,
    required this.writes,
  });

  @override
  final String path;
  final Map<String, Map<String, Object?>> writes;

  @override
  Future<void> set(Object? value) async {
    writes[path] = Map<String, Object?>.from(value as Map);
  }

  @override
  Future<void> update(Map<Object?, Object?> value) async {
    writes[path] = {
      ...(writes[path] ?? const <String, Object?>{}),
      ...Map<String, Object?>.from(value),
    };
  }

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTransferSessionService extends TransferSessionService {
  _FakeTransferSessionService()
      : super(
          authService: _ProgressAuthService(),
          functions: _MockFirebaseFunctions(),
        );

  final keepAliveCalls = <String>[];
  final clearedTransferIds = <String>[];

  @override
  Future<void> keepAliveActiveSession(String transferId) async {
    keepAliveCalls.add(transferId);
  }

  @override
  void clearKeepAliveState(String transferId) {
    clearedTransferIds.add(transferId);
  }
}

class _FakeAuthService extends AuthService {
  _FakeAuthService()
      : super(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );

  @override
  User? get currentUser => _FakeProgressUser();
}

class _ProgressAuthService extends _FakeAuthService {}

class _FakeProgressUser extends Fake implements User {
  @override
  String get uid => 'sender-1';
}

class _MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

void registerTransferProgressKeepaliveTests() {
  group('TransferProgressService keepalive integration', () {
    test('does not send a keepalive for the final progress update', () async {
      final db = _WriteTrackingFirebaseDatabase();
      final sessionService = _FakeTransferSessionService();
      final service = TransferProgressService(
        db: db,
        sessionService: sessionService,
        authService: _FakeAuthService(),
      );

      await service.createProgressNode(
        transferId: 'transfer-1',
        recipientUid: 'recipient-1',
        fileName: 'sample.txt',
        fileSize: 42,
      );
      sessionService.keepAliveCalls.clear();
      await service.updateProgress('transfer-1', 1.0);
      await Future<void>.delayed(Duration.zero);

      expect(sessionService.keepAliveCalls, isEmpty);
    });

    test('uses progress writes as session keepalive heartbeats', () async {
      final db = _WriteTrackingFirebaseDatabase();
      final sessionService = _FakeTransferSessionService();
      final service = TransferProgressService(
        db: db,
        sessionService: sessionService,
        authService: _FakeAuthService(),
      );

      await service.createProgressNode(
        transferId: 'transfer-1',
        recipientUid: 'recipient-1',
        fileName: 'sample.txt',
        fileSize: 42,
      );
      await service.updateProgress('transfer-1', 0.25);
      await Future<void>.delayed(Duration.zero);

      expect(sessionService.keepAliveCalls, ['transfer-1', 'transfer-1']);
      expect(
        db.writes['transfers/sender-1/transfer-1'],
        containsPair('progress', 0.25),
      );
    });

    test('clears the session keepalive state on terminal updates', () async {
      final db = _WriteTrackingFirebaseDatabase();
      final sessionService = _FakeTransferSessionService();
      final service = TransferProgressService(
        db: db,
        sessionService: sessionService,
        authService: _FakeAuthService(),
      );

      await service.markDone('transfer-1');
      await service.markCancelled('transfer-2');

      expect(sessionService.clearedTransferIds, ['transfer-1', 'transfer-2']);
    });
  });
}
