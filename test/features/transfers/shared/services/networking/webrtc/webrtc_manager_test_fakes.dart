import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/turn/turn_credentials_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';

/// Shared fakes for exercising WebRTCManager part-file extensions from tests.
///
/// Everything here avoids platform channels: Firebase is faked below, TURN is
/// stubbed, and the log/telemetry sinks are recording fakes registered in Zap.

class _FakeAuthUser implements fb_auth.User {
  _FakeAuthUser(this.uid);

  @override
  final String uid;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeWebRTCAuthService extends Fake implements AuthService {
  FakeWebRTCAuthService({required String uid})
      : _currentUser = _FakeAuthUser(uid);
  final fb_auth.User _currentUser;
  @override
  fb_auth.User? get currentUser => _currentUser;
}

class FakeTurnCredentialsService extends Fake
    implements TurnCredentialsService {
  int getCredentialCalls = 0;

  @override
  bool cachedCredentialsExpireWithin(Duration window) => false;

  @override
  Future<TurnCredentials?> getCredentials({
    bool force = false,
    Duration ttl = TurnCredentialsService.defaultTtl,
    Duration refreshWindow = TurnCredentials.expirySkew,
  }) async {
    getCredentialCalls++;
    return null;
  }

  @override
  void clearCache() {}
}

class RecordedTelemetryEvent {
  RecordedTelemetryEvent(this.transferId, this.step, this.data);
  final String transferId;
  final String step;
  final Map<String, dynamic>? data;
}

class FakeTransferTelemetryService extends Fake
    implements TransferTelemetryService {
  final recorded = <RecordedTelemetryEvent>[];

  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  void event(
    String transferId,
    String step, {
    Map<String, dynamic>? data,
  }) {
    recorded.add(RecordedTelemetryEvent(transferId, step, data));
  }
}

class FakeTransferLogFileService extends Fake
    implements TransferLogFileService {
  final lines = <String>[];

  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  void appendLine(String line) {
    lines.add(line);
  }
}

/// Captures [Zap.log] output by intercepting [debugPrint].
class ZapLogCapture {
  final List<String> lines = [];
  void Function(String?, {int? wrapWidth})? _previous;

  void install() {
    _previous = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) lines.add(message);
    };
  }

  void restore() {
    if (_previous != null) debugPrint = _previous!;
    _previous = null;
  }

  Iterable<String> matching(Pattern pattern) =>
      lines.where((line) => pattern.allMatches(line).isNotEmpty);
}

/// FirebaseDatabase fake memoizing refs and exposing a controllable
/// onChildAdded stream per ref, plus `.get()` snapshots for validation reads.
class FakeSignalFirebaseDatabase extends Fake implements FirebaseDatabase {
  final Map<String, FakeSignalDatabaseReference> refs = {};

  @override
  DatabaseReference ref([String? path]) {
    return refs.putIfAbsent(path ?? '', FakeSignalDatabaseReference.new);
  }

  FakeSignalDatabaseReference signalingRef(String userId, String deviceId) =>
      refs.putIfAbsent(
        'signaling/$userId/$deviceId',
        FakeSignalDatabaseReference.new,
      );

  void dispose() {
    for (final ref in refs.values) {
      ref.close();
    }
    refs.clear();
  }
}

class FakeSignalDatabaseReference implements DatabaseReference {
  final StreamController<DatabaseEvent> childAddedEvents =
      StreamController<DatabaseEvent>.broadcast(sync: true);
  int removeCalls = 0;

  Object? storedValue;
  final writes = <Object?>[];
  @override
  DatabaseReference push() => this;
  @override
  Future<void> set(Object? value) async {
    storedValue = value;
    writes.add(value);
  }

  @override
  Future<void> remove() async {
    removeCalls++;
  }

  @override
  Future<DataSnapshot> get() async =>
      FakeSignalDataSnapshot(value: storedValue, ref: this);

  /// Pushes a child-added event carrying [value]; returns the child ref whose
  /// remove() is invoked by listeners in their finally block.
  FakeSignalDatabaseReference emitChild(Object? value) {
    final childRef = FakeSignalDatabaseReference();
    childAddedEvents.add(FakeSignalDatabaseEvent(
      snapshot: FakeSignalDataSnapshot(value: value, ref: childRef),
    ));
    return childRef;
  }

  void close() {
    childAddedEvents.close();
  }

  @override
  Stream<DatabaseEvent> get onChildAdded => childAddedEvents.stream;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSignalDatabaseEvent implements DatabaseEvent {
  FakeSignalDatabaseEvent({required this.snapshot});

  @override
  final DataSnapshot snapshot;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSignalDataSnapshot implements DataSnapshot {
  FakeSignalDataSnapshot({required this.value, required this.ref});

  @override
  final Object? value;

  @override
  bool get exists => value != null;

  /// Reference of this snapshot (a [FakeSignalDatabaseReference] in practice).
  /// Declared as Object to avoid importing beyond the database facade.
  @override
  final DatabaseReference ref;

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
