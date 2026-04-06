import 'package:fake_async/fake_async.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_models.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_service.dart';

void main() {
  group('WebRTCSignalingService.sendCandidate', () {
    test('falls back to single-candidate writes for legacy peers', () {
      fakeAsync((async) {
        final db = _FakeFirebaseDatabase();
        final service = WebRTCSignalingService(
          'local-user',
          db: db,
          candidateBatchWindow: const Duration(milliseconds: 40),
        );
        addTearDown(service.dispose);

        service.sendCandidate(
          'remote-user',
          'remote-device',
          'local-device',
          'transfer-1',
          const WebRTCIceCandidateSignal(
            senderId: 'ignored',
            senderDeviceId: 'ignored',
            transferId: 'transfer-1',
            timestamp: 1,
            candidate: 'candidate:1 1 udp 1 10.0.0.1 9 typ host',
            sdpMid: 'data',
            sdpMLineIndex: 0,
          ),
        );
        service.sendCandidate(
          'remote-user',
          'remote-device',
          'local-device',
          'transfer-1',
          const WebRTCIceCandidateSignal(
            senderId: 'ignored',
            senderDeviceId: 'ignored',
            transferId: 'transfer-1',
            timestamp: 2,
            candidate: 'candidate:2 1 udp 1 203.0.113.1 9 typ srflx',
            sdpMid: 'data',
            sdpMLineIndex: 0,
          ),
        );

        async.elapse(const Duration(milliseconds: 45));
        async.flushMicrotasks();

        expect(db.writes, hasLength(2));
        expect(db.writes[0].path, contains('signaling/remote-user/remote-device'));
        expect(db.writes[0].value['type'], 'candidate');
        expect(db.writes[1].value['type'], 'candidate');
      });
    });

    test('sends a candidate batch only after remote support is negotiated', () {
      fakeAsync((async) {
        final db = _FakeFirebaseDatabase();
        final service = WebRTCSignalingService(
          'local-user',
          db: db,
          candidateBatchWindow: const Duration(milliseconds: 40),
        );
        addTearDown(service.dispose);

        service.sendCandidate(
          'remote-user',
          'remote-device',
          'local-device',
          'transfer-1',
          const WebRTCIceCandidateSignal(
            senderId: 'ignored',
            senderDeviceId: 'ignored',
            transferId: 'transfer-1',
            timestamp: 1,
            candidate: 'candidate:1 1 udp 1 10.0.0.1 9 typ host',
            sdpMid: 'data',
            sdpMLineIndex: 0,
          ),
          allowBatching: true,
        );
        service.sendCandidate(
          'remote-user',
          'remote-device',
          'local-device',
          'transfer-1',
          const WebRTCIceCandidateSignal(
            senderId: 'ignored',
            senderDeviceId: 'ignored',
            transferId: 'transfer-1',
            timestamp: 2,
            candidate: 'candidate:2 1 udp 1 203.0.113.1 9 typ srflx',
            sdpMid: 'data',
            sdpMLineIndex: 0,
          ),
          allowBatching: true,
        );

        async.elapse(const Duration(milliseconds: 45));
        async.flushMicrotasks();

        expect(db.writes, hasLength(1));
        expect(db.writes.single.value['type'], 'candidate_batch');
        expect(db.writes.single.value['candidates'], hasLength(2));
      });
    });
  });
}

class _FakeFirebaseDatabase implements FirebaseDatabase {
  final writes = <_RecordedWrite>[];
  int _counter = 0;

  @override
  DatabaseReference ref([String? path]) =>
      _FakeDatabaseReference._(this, path ?? '');

  void record(String path, Map<String, dynamic> value) {
    writes.add(_RecordedWrite(path: path, value: value));
  }

  String nextPushPath(String path) => '$path/auto-${_counter++}';

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDatabaseReference implements DatabaseReference {
  _FakeDatabaseReference._(this._db, this._path);

  final _FakeFirebaseDatabase _db;
  final String _path;

  @override
  DatabaseReference push() =>
      _FakeDatabaseReference._(_db, _db.nextPushPath(_path));

  @override
  Future<void> set(Object? value) async {
    _db.record(_path, Map<String, dynamic>.from(value! as Map));
  }

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordedWrite {
  const _RecordedWrite({
    required this.path,
    required this.value,
  });

  final String path;
  final Map<String, dynamic> value;
}
