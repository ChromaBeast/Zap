import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';

void main() {
  group('TransferProgressService runtime writes', () {
    test('drops permission-denied progress writes', () async {
      final db = _ScriptedDatabase(updateError: _permissionDenied());
      final service = _service(db);

      await expectLater(service.updateProgress('transfer-1', 0.4), completes);
      await expectLater(service.markConnecting('transfer-1'), completes);
      await expectLater(service.markFailed('transfer-1', 'boom'), completes);
      expect(db.updatedPaths, contains('transfers/sender-1/transfer-1'));
    });

    test('still surfaces other write failures', () async {
      final db = _ScriptedDatabase(updateError: StateError('offline'));
      final service = _service(db);

      await expectLater(
        service.updateProgress('transfer-1', 0.4),
        throwsStateError,
      );
    });

    test('removes the node after the terminal retention', () {
      fakeAsync((async) {
        final db = _ScriptedDatabase();
        final service = _service(db);

        service.markFailed('transfer-1', 'boom');
        async.elapse(TransferProgressService.defaultTerminalRetention);

        expect(db.removedPaths, ['transfers/sender-1/transfer-1']);
      });
    });

    test('a retry with the same id cancels the earlier cleanup', () {
      fakeAsync((async) {
        final db = _ScriptedDatabase();
        final service = _service(db);

        service.markFailed('transfer-1', 'boom');
        async.elapse(const Duration(seconds: 30));
        service.createProgressNode(
          transferId: 'transfer-1',
          recipientUid: 'recipient-1',
          fileName: 'sample.txt',
          fileSize: 42,
        );
        async.elapse(TransferProgressService.defaultTerminalRetention * 2);

        expect(db.removedPaths, isEmpty);
      });
    });
  });
}

FirebaseException _permissionDenied() => FirebaseException(
      plugin: 'firebase_database',
      code: 'permission-denied',
      message: "Client doesn't have permission to access the desired data.",
    );

TransferProgressService _service(_ScriptedDatabase db) {
  return TransferProgressService(
    db: db,
    sessionService: _NoopSessionService(),
    authService: _SenderAuthService(),
  );
}

class _ScriptedDatabase implements FirebaseDatabase {
  _ScriptedDatabase({this.updateError});

  final Object? updateError;
  final updatedPaths = <String>[];
  final removedPaths = <String>[];

  @override
  DatabaseReference ref([String? path]) => _ScriptedReference(this, path ?? '');

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ScriptedReference implements DatabaseReference {
  _ScriptedReference(this._db, this.path);

  final _ScriptedDatabase _db;

  @override
  final String path;

  @override
  Future<void> set(Object? value) async {}

  @override
  Future<void> update(Map<Object?, Object?> value) async {
    _db.updatedPaths.add(path);
    final error = _db.updateError;
    if (error != null) throw error;
  }

  @override
  Future<void> remove() async {
    _db.removedPaths.add(path);
  }

  @override
  Object noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoopSessionService extends TransferSessionService {
  _NoopSessionService()
      : super(authService: _SenderAuthService(), functions: _MockFunctions());

  @override
  Future<void> keepAliveActiveSession(String transferId) async {}

  @override
  void clearKeepAliveState(String transferId) {}
}

class _SenderAuthService extends AuthService {
  _SenderAuthService()
      : super(auth: _MockFirebaseAuth(), firestore: _MockFirestore());

  @override
  User? get currentUser => _SenderUser();
}

class _SenderUser extends Fake implements User {
  @override
  String get uid => 'sender-1';
}

class _MockFunctions extends Mock implements FirebaseFunctions {}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirestore extends Mock implements FirebaseFirestore {}
