import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart' hide Query;
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/database/database.dart';

class PrivacyFirestore extends Fake implements FirebaseFirestore {
  final documents = <String, Map<String, dynamic>>{};
  final committed = <Map<String, dynamic>>[];
  final deletes = <String>[];
  bool fail = false;
  bool failReads = false;

  /// Whether reads that must reach the server fail.
  bool offline = false;
  Completer<void>? pending;
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, path);
  @override
  WriteBatch batch() => _Batch(this);
}

class PrivacyFriends extends FriendsService {
  PrivacyFriends(PrivacyFirestore firestore, AppDatabase db, {super.functions})
      : super(
            firestore: firestore,
            auth: _Auth(),
            rtdb: _Database(),
            localDb: db);
  @override
  void onInit() {}
}

AppDatabase privacyDatabase() => AppDatabase(NativeDatabase.memory());

class _Auth extends Fake implements FirebaseAuth {
  @override
  User get currentUser => _User();
}

class _User extends Fake implements User {
  @override
  String get uid => 'owner';
  @override
  bool get isAnonymous => false;
  @override
  bool get emailVerified => true;
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'fake-token';
  @override
  Future<void> reload() async {}
}

class _Database extends Fake implements FirebaseDatabase {}

// ignore: subtype_of_sealed_class
class _Collection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.db, this.path);
  final PrivacyFirestore db;
  @override
  final String path;
  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _Document(db, '$path/$id');
  @override
  Query<Map<String, dynamic>> orderBy(Object field,
          {bool descending = false}) =>
      this;
  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    if (db.failReads) throw StateError('Read rejected');
    return _QueryResult([
      for (final entry in db.documents.entries)
        if (entry.key.startsWith('$path/') &&
            !entry.key.substring(path.length + 1).contains('/'))
          _Snapshot(entry.key.split('/').last, entry.value)
    ]);
  }
}

// ignore: subtype_of_sealed_class
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _Document(this.db, this.path);
  final PrivacyFirestore db;
  @override
  final String path;
  @override
  CollectionReference<Map<String, dynamic>> collection(String child) =>
      _Collection(db, '$path/$child');
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    if (db.failReads || (db.offline && options?.source == Source.server)) {
      throw StateError('Read rejected');
    }
    return _Snapshot(path.split('/').last, db.documents[path] ?? {});
  }

  @override
  Future<void> delete() async {
    if (db.fail) throw StateError('Delete rejected');
    db.documents.remove(path);
    db.deletes.add(path);
  }

  @override
  Future<void> update(Map<Object, Object?> data) async {
    if (db.fail) throw StateError('Update rejected');
    db.documents
        .putIfAbsent(path, () => {})
        .addAll(Map<String, dynamic>.from(data));
  }
}

// ignore: subtype_of_sealed_class
class _Snapshot extends Fake
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this.id, this.values);
  @override
  final String id;
  final Map<String, dynamic> values;
  @override
  Map<String, dynamic> data() => Map.of(values);
}

class _QueryResult extends Fake implements QuerySnapshot<Map<String, dynamic>> {
  _QueryResult(this.docs);
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
}

class _Batch extends Fake implements WriteBatch {
  _Batch(this.db);
  final PrivacyFirestore db;
  final updates = <(String, Map<String, dynamic>)>[];
  final deletes = <String>[];
  @override
  void delete(DocumentReference document) =>
      deletes.add((document as _Document).path);
  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    updates.add(
        ((document as _Document).path, Map<String, dynamic>.from(data as Map)));
  }

  @override
  Future<void> commit() async {
    await db.pending?.future;
    if (db.fail) throw StateError('Preferences rejected');
    for (final path in deletes) {
      db.documents.remove(path);
      db.deletes.add(path);
    }
    for (final update in updates) {
      db.documents.putIfAbsent(update.$1, () => {}).addAll(update.$2);
      db.committed.add(update.$2);
    }
  }
}
