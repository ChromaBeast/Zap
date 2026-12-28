import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart' hide Query;
import 'package:flutter_test/flutter_test.dart';

class SyncUser extends Fake implements User {
  @override
  String get uid => 'me';
  @override
  String get email => 'me@example.com';
}

class SyncAuth extends Fake implements FirebaseAuth {
  @override
  final User currentUser = SyncUser();
}

/// Serves `users/me/friends` from [friends] and everything else as empty.
class SyncFirestore extends Fake implements FirebaseFirestore {
  final friends = StreamController<QuerySnapshot<Map<String, dynamic>>>();
  final documents = <String, Map<String, dynamic>>{};

  /// Whether a read that must reach the server fails.
  bool offline = false;

  /// Holds back document reads that start while it is set.
  Completer<void>? readGate;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, path);
}

// ignore: subtype_of_sealed_class
class _Collection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.db, this.path);
  final SyncFirestore db;
  @override
  final String path;
  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _Document(db, '$path/$id');
  @override
  CollectionReference<R> withConverter<R extends Object?>({
    required FromFirestore<R> fromFirestore,
    required ToFirestore<R> toFirestore,
  }) =>
      this as CollectionReference<R>;
  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) =>
      path == 'users/me/friends' ? db.friends.stream : const Stream.empty();
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _Document(this.db, this.path);
  final SyncFirestore db;
  @override
  final String path;
  @override
  CollectionReference<Map<String, dynamic>> collection(String child) =>
      _Collection(db, '$path/$child');
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    if (db.offline) throw StateError('offline');
    final data = db.documents[path];
    await db.readGate?.future;
    return SyncDocument(path.split('/').last, data);
  }
}

// ignore: subtype_of_sealed_class
class SyncDocument extends Fake
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  SyncDocument(this.id, this.values);
  @override
  final String id;
  final Map<String, dynamic>? values;
  @override
  bool get exists => values != null;
  @override
  Map<String, dynamic> data() => {...?values};
}

class SyncChange extends Fake implements DocumentChange<Map<String, dynamic>> {
  SyncChange(this.type, String friendId)
      : doc = SyncDocument(friendId, {
          'userId': friendId,
          'email': '$friendId@example.com',
          'displayName': friendId,
        });
  @override
  final DocumentChangeType type;
  @override
  final DocumentSnapshot<Map<String, dynamic>> doc;
}

class SyncSnapshot extends Fake
    implements QuerySnapshot<Map<String, dynamic>> {
  SyncSnapshot(this.docChanges, {int docs = 1, bool fromCache = false})
      : docs = List.filled(docs, SyncDocument('any', const {})),
        metadata = _Metadata(fromCache);
  @override
  final List<DocumentChange<Map<String, dynamic>>> docChanges;
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
  @override
  final SnapshotMetadata metadata;
}

class _Metadata extends Fake implements SnapshotMetadata {
  _Metadata(this.isFromCache);
  @override
  final bool isFromCache;
}

class SyncDatabase extends Fake implements FirebaseDatabase {
  /// Every write as (path, value); null is a removal.
  final writes = <(String, Object?)>[];
  Object? stored;
  @override
  DatabaseReference ref([String? path]) => _Ref(this, path ?? '');
}

class _Ref extends Fake implements DatabaseReference {
  _Ref(this.db, this.path);
  final SyncDatabase db;
  @override
  final String path;
  @override
  Future<void> set(Object? value) async => db.writes.add((path, value));
  @override
  Future<void> update(Map<String, Object?> value) async =>
      db.writes.add((path, value));
  @override
  Future<void> remove() async => db.writes.add((path, null));
  @override
  Future<DataSnapshot> get() async => _Data(db.stored);
  @override
  Stream<DatabaseEvent> get onValue => const Stream.empty();
}

class _Data extends Fake implements DataSnapshot {
  _Data(this.value);
  @override
  final Object? value;
}
