part of 'friend_share_receive_test.dart';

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

  void emitProgressMap({
    required String senderUid,
    required String transferId,
    required Map<String, dynamic> data,
  }) {
    final path = 'transfers/$senderUid/$transferId';
    final ref = _refs.putIfAbsent(path, _FakeDatabaseReference.new);
    ref.emit(data);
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

class _FakeDatabaseReference implements DatabaseReference {
  _FakeDatabaseReference()
      : _events = StreamController<DatabaseEvent>.broadcast(sync: true);

  final StreamController<DatabaseEvent> _events;

  @override
  Stream<DatabaseEvent> get onValue => _events.stream;
  @override
  Stream<DatabaseEvent> get onChildAdded => const Stream<DatabaseEvent>.empty();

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
  Future<void> remove() async {}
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
