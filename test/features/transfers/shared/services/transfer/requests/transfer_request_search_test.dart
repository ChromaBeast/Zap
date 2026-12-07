import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'transfer_request_lifecycle_fakes.dart';

class _Firestore extends Fake implements FirebaseFirestore {
  final query = _Query();
  @override
  Query<Map<String, dynamic>> collectionGroup(String collectionPath) {
    expect(collectionPath, 'public');
    return query;
  }
}

// A recording fake: mutable, and Query is sealed to production code.
// ignore: subtype_of_sealed_class, must_be_immutable
class _Query extends Fake implements Query<Map<String, dynamic>> {
  final conditions = <({Object field, Object? value})>[];
  final outcomes = <List<QueryDocumentSnapshot<Map<String, dynamic>>>>[];
  Completer<QuerySnapshot<Map<String, dynamic>>>? pending;
  int reads = 0;
  @override
  Query<Map<String, dynamic>> where(Object field,
      {Object? isEqualTo,
      Object? isNotEqualTo,
      Object? isLessThan,
      Object? isLessThanOrEqualTo,
      Object? isGreaterThan,
      Object? isGreaterThanOrEqualTo,
      Object? arrayContains,
      Iterable<Object?>? arrayContainsAny,
      Iterable<Object?>? whereIn,
      Iterable<Object?>? whereNotIn,
      bool? isNull}) {
    conditions.add((field: field, value: isEqualTo));
    return this;
  }

  @override
  Query<Map<String, dynamic>> limit(int limit) {
    expect(limit, 1);
    return this;
  }

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    reads++;
    if (pending != null) return pending!.future;
    return _Snapshot(outcomes.removeAt(0));
  }
}

class _Snapshot extends Fake implements QuerySnapshot<Map<String, dynamic>> {
  _Snapshot(this.docs);
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
}

// ignore: subtype_of_sealed_class
class _Doc extends Fake implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _Doc(this.value);
  final Map<String, dynamic> value;
  @override
  Map<String, dynamic> data() => value;
}

void main() {
  late _Firestore firestore;
  late TransferRequestService service;
  setUp(() {
    firestore = _Firestore();
    service = TransferRequestService(
        authService: RequestAuth(),
        db: RequestDatabase(),
        firestore: firestore);
  });
  test('normalizes searchable email and caches normalized repeated lookup',
      () async {
    firestore.query.outcomes.add([
      _Doc({'uid': 'user', 'email': 'Found@Example.test'})
    ]);
    expect(await service.searchUserByEmail('  SearchCache@Example.test '),
        {'uid': 'user', 'email': 'Found@Example.test'});
    expect(await service.searchUserByEmail('searchcache@example.test'),
        {'uid': 'user', 'email': 'Found@Example.test'});
    expect(firestore.query.reads, 1);
    expect(firestore.query.conditions.single,
        (field: 'searchableEmail', value: 'searchcache@example.test'));
    expect(await service.searchUserByEmail(' '), isNull);
  });
  test('exact email fallback supports legacy records and caches misses',
      () async {
    firestore.query.outcomes.addAll([
      [],
      [
        _Doc({'uid': 'legacy'})
      ]
    ]);
    expect(await service.searchUserByEmail('LegacyCache@Example.test'),
        {'uid': 'legacy', 'email': 'LegacyCache@Example.test'});
    expect(firestore.query.conditions.last,
        (field: 'email', value: 'LegacyCache@Example.test'));
    firestore.query.outcomes.addAll([[], []]);
    expect(
        await service.searchUserByEmail('missingcache@example.test'), isNull);
    expect(
        await service.searchUserByEmail('missingcache@example.test'), isNull);
    expect(firestore.query.reads, 4);
  });
  test('concurrent search shares one read and a failed read can retry',
      () async {
    firestore.query.pending = Completer();
    final one = service.searchUserByEmail('concurrentcache@example.test');
    final two = service.searchUserByEmail('CONCURRENTCACHE@example.test');
    firestore.query.pending!.complete(_Snapshot([
      _Doc({'uid': 'user'})
    ]));
    expect(await one, await two);
    expect(firestore.query.reads, 1);
    firestore.query.pending = Completer();
    final broken = service.searchUserByEmail('retrycache@example.test');
    final assertion = expectLater(broken, throwsStateError);
    firestore.query.pending!.completeError(StateError('network'));
    await assertion;
    firestore.query.pending = null;
    firestore.query.outcomes.add([
      _Doc({'uid': 'retried'})
    ]);
    expect((await service.searchUserByEmail('retrycache@example.test'))!['uid'],
        'retried');
  });
}
