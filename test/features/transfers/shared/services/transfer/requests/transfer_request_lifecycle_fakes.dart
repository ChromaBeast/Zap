import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' hide Query;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';

class RequestAuth extends Fake implements AuthService {
  @override
  User? user = RequestUser('sender');
  final changes = StreamController<User?>.broadcast(sync: true);
  @override
  User? get currentUser => user;
  @override
  bool get hasVerifiedSession => true;
  @override
  Stream<User?> get userChanges => changes.stream;
}

class RequestUser extends Fake implements User {
  RequestUser(this.uid);
  @override
  final String uid;
  @override
  bool get isAnonymous => false;
}

class RequestFunctions extends Fake implements FirebaseFunctions {
  final calls = <({String name, Map payload})>[];
  final outcomes = <Object?>[];
  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) =>
      RequestCallable((payload) async {
        calls.add((name: name, payload: payload as Map));
        final outcome = outcomes.isEmpty
            ? {'requestId': 'request-${calls.length}'}
            : outcomes.removeAt(0);
        if (outcome is Exception) throw outcome;
        return outcome;
      });
}

class RequestCallable extends Fake implements HttpsCallable {
  RequestCallable(this.callback);
  final Future<Object?> Function(Object?) callback;
  @override
  Future<HttpsCallableResult<T>> call<T>([Object? parameters]) async =>
      RequestResult<T>((await callback(parameters)) as T);
}

class RequestResult<T> implements HttpsCallableResult<T> {
  RequestResult(this.data);
  @override
  final T data;
}

class RequestDatabase extends Fake implements FirebaseDatabase {
  final paths = <String>[];
  final refs = <String, RequestRef>{};
  @override
  DatabaseReference ref([String? path]) {
    paths.add(path!);
    return refs.putIfAbsent(path, RequestRef.new);
  }

  Future<void> dispose() async {
    for (final ref in refs.values) {
      await ref.events.close();
    }
  }
}

class RequestRef extends Fake implements DatabaseReference {
  final events = StreamController<DatabaseEvent>.broadcast(sync: true);
  Object? value;
  final updates = <Map<String, Object?>>[];
  @override
  Future<void> update(Map<String, Object?> value) async {
    updates.add(value);
  }

  @override
  Future<void> remove() async {
    value = null;
  }

  Object? readError;
  String? order;
  Object? match;
  @override
  Query orderByChild(String path) {
    order = path;
    return this;
  }

  @override
  Query equalTo(Object? value, {String? key}) {
    match = value;
    return this;
  }

  @override
  Stream<DatabaseEvent> get onValue => events.stream;
  @override
  Future<DataSnapshot> get() async {
    if (readError != null) throw readError!;
    return RequestSnapshot(value);
  }

  void emit(Object? value) => events.add(RequestEvent(RequestSnapshot(value)));
}

class RequestSnapshot extends Fake implements DataSnapshot {
  RequestSnapshot(this.value);
  @override
  final Object? value;
}

class RequestEvent extends Fake implements DatabaseEvent {
  RequestEvent(this.snapshot);
  @override
  final DataSnapshot snapshot;
}

class RequestFirestore extends Fake implements FirebaseFirestore {}
