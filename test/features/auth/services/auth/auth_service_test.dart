import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

void main() {
  setUp(() async {
    await Zap.reset();
    await initTestStorage('auth_service');
    await GetStorage.init();
    await GetStorage().erase();
    // Already claimed, so auth events need no disk write to get through.
    await GetStorage().write('auth.local_data_owner_uid', 'alice');
  });
  tearDown(() => GetStorage().save());

  group('AuthService', () {
    test('a sync never writes back stored privacy choices', () async {
      final batch = _FakeWriteBatch();
      final service = _service(batch, _FakeDocumentSnapshot({
        'visibility': 'hidden',
        'acceptsInvites': false,
      }));
      service.onInit();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(batch.setCalls, hasLength(2));
      for (final call in batch.setCalls) {
        expect(call.data.containsKey('visibility'), isFalse);
        expect(call.data.containsKey('acceptsInvites'), isFalse);
      }
    });

    test('a cached copy without privacy fields restores no defaults', () async {
      for (final fromCache in [true, false]) {
        final batch = _FakeWriteBatch();
        final service = _service(
            batch, _FakeDocumentSnapshot(const {}, fromCache));
        service.onInit();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(batch.setCalls, hasLength(2));
        for (final call in batch.setCalls) {
          expect(call.data.containsKey('visibility'), !fromCache);
          expect(call.data.containsKey('acceptsInvites'), !fromCache);
        }
      }
    });

    test('data without a recorded owner is judged by its account caches', () {
      expect(localDataLooksForeign(['theme', 'history'], 'alice'), isFalse);
      expect(localDataLooksForeign(['zap_friend_reqs_in_bob'], 'alice'), isTrue);
      expect(
          localDataLooksForeign(
              ['zap_friend_reqs_in_bob', 'zap_discovery_prefs_alice'],
              'alice'),
          isFalse);
    });

    test('a first claim keeps the data and records the owner', () async {
      final storage = GetStorage();
      await storage.remove('auth.local_data_owner_uid');
      await storage.write('history', 'kept');
      await _service(_FakeWriteBatch(), _FakeDocumentSnapshot())
          .userChanges
          .first;
      expect(storage.read<String>('history'), 'kept');
      expect(storage.read<String>('auth.local_data_owner_uid'), 'alice');
    });

    test('a different account does not inherit local data', () async {
      final storage = GetStorage();
      final service = _service(_FakeWriteBatch(), _FakeDocumentSnapshot());
      // The same account keeps its data.
      await storage.write('auth.local_data_owner_uid', 'alice');
      await storage.write('history', 'kept');
      await service.userChanges.first;
      expect(storage.read<String>('history'), 'kept');

      await storage.write('auth.local_data_owner_uid', 'bob');
      await service.userChanges.first;
      expect(storage.read<String>('history'), isNull);
      expect(storage.read<String>('auth.local_data_owner_uid'), 'alice');
    });

    test('backfills the signed-in user directory record on startup', () async {
      final user = _FakeUser(
        uid: 'alice',
        email: 'alice@example.com',
        displayName: 'Alice',
      );
      final auth = _FakeFirebaseAuth(user);
      final batch = _FakeWriteBatch();
      final snapshot = _FakeDocumentSnapshot();
      final publicDoc = _FakeDocumentReference();
      final publicCollection = _FakePublicCollection(publicDoc);
      final userDoc = _FakeUserDocument(publicCollection, snapshot);
      final users = _FakeUsersCollection(userDoc);
      final firestore = _FakeFirebaseFirestore(users, batch);

      final service = AuthService(auth: auth, firestore: firestore);
      service.onInit();
      // Two zero-duration flushes to let onInit's async stream events land.
      // No real waiting here — for timed behavior use fake_async instead.
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(batch.commitCalls, 1);
      expect(batch.setCalls, hasLength(2));

      final userSet =
          batch.setCalls.firstWhere((call) => identical(call.ref, userDoc));
      expect(userSet.data['uid'], 'alice');
      expect(userSet.data['email'], 'alice@example.com');
      expect(userSet.data['searchableEmail'], 'alice@example.com');
      // The rules check the token's verified claim, so it is refreshed first.
      expect(user.tokenRefreshes, 1);
      expect(userSet.data['displayName'], 'Alice');

      final publicSet =
          batch.setCalls.firstWhere((call) => identical(call.ref, publicDoc));
      expect(publicSet.data['uid'], 'alice');
      // Other users can read the public profile, so its email is cleared.
      expect(publicSet.data['email'], FieldValue.delete());
      expect(publicSet.data['searchableEmail'], FieldValue.delete());
      expect(publicSet.data['displayName'], 'Alice');
    });

    test('leaves an unverified email out of search', () async {
      final user = _FakeUser(
        uid: 'alice',
        email: 'alice@example.com',
        displayName: 'Alice',
        emailVerified: false,
      );
      final auth = _FakeFirebaseAuth(user);
      final batch = _FakeWriteBatch();
      final snapshot = _FakeDocumentSnapshot();
      final publicDoc = _FakeDocumentReference();
      final publicCollection = _FakePublicCollection(publicDoc);
      final userDoc = _FakeUserDocument(publicCollection, snapshot);
      final users = _FakeUsersCollection(userDoc);
      final firestore = _FakeFirebaseFirestore(users, batch);

      final service = AuthService(auth: auth, firestore: firestore);
      service.onInit();
      // Two zero-duration flushes to let onInit's async stream events land.
      // No real waiting here — for timed behavior use fake_async instead.
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(batch.commitCalls, 1);
      expect(batch.setCalls, hasLength(2));

      final userSet =
          batch.setCalls.firstWhere((call) => identical(call.ref, userDoc));
      expect(userSet.data['uid'], 'alice');
      expect(userSet.data['email'], 'alice@example.com');
      expect(userSet.data.containsKey('searchableEmail'), isTrue);
      expect(userSet.data['searchableEmail'], isNull);
      expect(user.tokenRefreshes, 0);
      expect(userSet.data['displayName'], 'Alice');

      final publicSet =
          batch.setCalls.firstWhere((call) => identical(call.ref, publicDoc));
      expect(publicSet.data['uid'], 'alice');
      // Other users can read the public profile, so its email is cleared.
      expect(publicSet.data['email'], FieldValue.delete());
      expect(publicSet.data['searchableEmail'], FieldValue.delete());
      expect(publicSet.data['displayName'], 'Alice');
    });
  });
}

AuthService _service(_FakeWriteBatch batch, _FakeDocumentSnapshot snapshot) {
  final user = _FakeUser(
    uid: 'alice',
    email: 'alice@example.com',
    displayName: 'Alice',
  );
  final userDoc = _FakeUserDocument(
      _FakePublicCollection(_FakeDocumentReference()), snapshot);
  return AuthService(
    auth: _FakeFirebaseAuth(user),
    firestore: _FakeFirebaseFirestore(_FakeUsersCollection(userDoc), batch),
  );
}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {
  _FakeFirebaseFirestore(this.users, this.writeBatch);

  final CollectionReference<Map<String, dynamic>> users;
  final _FakeWriteBatch writeBatch;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    if (path != 'users') {
      throw UnimplementedError('Unexpected collection path: $path');
    }
    return users;
  }

  @override
  WriteBatch batch() => writeBatch;
}

class _FakeWriteBatch extends Fake implements WriteBatch {
  final List<_SetCall> setCalls = <_SetCall>[];
  int commitCalls = 0;

  @override
  void set<T>(
    DocumentReference<T> document,
    T data, [
    SetOptions? options,
  ]) {
    setCalls.add(
      _SetCall(
        ref: document as DocumentReference<Object?>,
        data: Map<String, Object?>.from(data as Map),
      ),
    );
  }

  @override
  Future<void> commit() async {
    commitCalls += 1;
  }
}

class _SetCall {
  _SetCall({
    required this.ref,
    required this.data,
  });

  final DocumentReference<Object?> ref;
  final Map<String, Object?> data;
}

// ignore: subtype_of_sealed_class
class _FakeUsersCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _FakeUsersCollection(this.userDoc);

  final DocumentReference<Map<String, dynamic>> userDoc;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) => userDoc;
}

// ignore: subtype_of_sealed_class
class _FakePublicCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _FakePublicCollection(this.publicDoc);

  final DocumentReference<Map<String, dynamic>> publicDoc;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) => publicDoc;
}

// ignore: subtype_of_sealed_class
class _FakeUserDocument extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _FakeUserDocument(this.publicCollection, this.snapshot);

  final CollectionReference<Map<String, dynamic>> publicCollection;
  final DocumentSnapshot<Map<String, dynamic>> snapshot;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    if (path != 'public') {
      throw UnimplementedError('Unexpected subcollection path: $path');
    }
    return publicCollection;
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    return snapshot;
  }
}

// ignore: subtype_of_sealed_class
class _FakeDocumentReference extends Fake
    implements DocumentReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _FakeDocumentSnapshot extends Fake
    implements DocumentSnapshot<Map<String, dynamic>> {
  _FakeDocumentSnapshot([this.values, this.fromCache = false]);

  final Map<String, dynamic>? values;
  final bool fromCache;

  @override
  SnapshotMetadata get metadata => _FakeMetadata(fromCache);

  @override
  bool get exists => values != null;

  @override
  Map<String, dynamic>? data() => values;
}

class _FakeMetadata extends Fake implements SnapshotMetadata {
  _FakeMetadata(this.isFromCache);

  @override
  final bool isFromCache;
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  _FakeFirebaseAuth(this.user);

  final User user;

  @override
  Stream<User?> authStateChanges() =>
      Stream<User?>.value(user).asBroadcastStream();

  @override
  Stream<User?> idTokenChanges() =>
      Stream<User?>.value(user).asBroadcastStream();

  @override
  User? get currentUser => user;
}

class _FakeUser extends Fake implements User {
  _FakeUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.emailVerified = true,
  });

  @override
  final bool emailVerified;

  int tokenRefreshes = 0;

  @override
  bool get isAnonymous => false;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async {
    if (forceRefresh) tokenRefreshes++;
    return 'token';
  }

  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;

  @override
  String? get photoURL => null;
}
