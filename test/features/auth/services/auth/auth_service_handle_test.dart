import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';

void main() {
  late _UserDoc doc;
  late AuthService service;

  setUp(() {
    doc = _UserDoc();
    service = AuthService(
      auth: _Auth(_User()),
      firestore: _Firestore(_Users(doc)),
    );
  });

  test('a failed lookup is unknown, not a missing handle', () async {
    doc.error =
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');

    expect(await service.currentAccountHasHandle(), isNull);
    expect(await service.currentAccountHandle(), isNull);
  });

  test('a failure is not cached, so the next lookup can succeed', () async {
    doc.error =
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    expect(await service.currentAccountHasHandle(), isNull);

    doc
      ..error = null
      ..data = {'handle': 'alice_1'};
    expect(await service.currentAccountHasHandle(), isTrue);
    expect(await service.currentAccountHandle(), 'alice_1');
    expect(doc.reads, 2);
  });

  test('a successful read without a handle reports none', () async {
    doc.data = {'handle': '  '};

    expect(await service.currentAccountHasHandle(), isFalse);
    expect(await service.currentAccountHandle(), isNull);
    expect(doc.reads, 1);
  });
}

class _Auth extends Fake implements FirebaseAuth {
  _Auth(this.currentUser);

  @override
  final User? currentUser;
}

class _User extends Fake implements User {
  @override
  String get uid => 'alice';
}

class _Firestore extends Fake implements FirebaseFirestore {
  _Firestore(this.users);

  final CollectionReference<Map<String, dynamic>> users;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) => users;
}

// ignore: subtype_of_sealed_class
class _Users extends Fake implements CollectionReference<Map<String, dynamic>> {
  _Users(this.userDoc);

  final DocumentReference<Map<String, dynamic>> userDoc;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) => userDoc;
}

// ignore: subtype_of_sealed_class, must_be_immutable
class _UserDoc extends Fake implements DocumentReference<Map<String, dynamic>> {
  Object? error;
  Map<String, dynamic>? data;
  int reads = 0;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get(
      [GetOptions? options]) async {
    reads++;
    final failure = error;
    if (failure != null) throw failure;
    return _Snapshot(data);
  }
}

// ignore: subtype_of_sealed_class
class _Snapshot extends Fake implements DocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this._data);

  final Map<String, dynamic>? _data;

  @override
  Map<String, dynamic>? data() => _data;
}
