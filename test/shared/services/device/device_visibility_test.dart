import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/services/device/device_service.dart';

import '../../get_storage_test_support.dart';

class _User extends Fake implements User {
  _User(this.uid);
  @override
  final String uid;
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  User? currentUser = _User('owner');
}

class _Snapshot extends Fake implements DataSnapshot {
  _Snapshot(this.value);
  @override
  final Object? value;
}

class _Reference extends Fake implements DatabaseReference {
  _Reference(this.db);
  final _Database db;
  @override
  Future<DataSnapshot> get() async => _Snapshot(db.presence);
  @override
  Future<void> update(Map<String, Object?> value) async =>
      db.updates.add(value);
}

class _Database extends Fake implements FirebaseDatabase {
  Object? presence;
  final updates = <Map<String, Object?>>[];
  @override
  DatabaseReference ref([String? path]) {
    expect(path, 'presence/owner');
    return _Reference(this);
  }
}

void main() {
  late GetStorage storage;
  late _Auth auth;
  late _Database db;
  late DeviceService service;

  setUp(() async {
    storage = await initTestStorage('device_visibility');
    auth = _Auth();
    db = _Database();
    service = DeviceService(db: db, auth: auth, storage: storage);
  });

  test('an unknown preference publishes nothing until it is known', () async {
    service.hydrateOnlineStatusVisibility();
    expect(service.publishesPresence, isFalse);

    await service.setShareOnlineStatus(true);
    expect(service.publishesPresence, isTrue);

    // The next start reads it from the cache.
    final restarted = DeviceService(db: db, auth: auth, storage: storage)
      ..hydrateOnlineStatusVisibility();
    expect(restarted.publishesPresence, isTrue);
  });

  test('another account does not inherit the previous choice', () async {
    await service.setShareOnlineStatus(true);
    auth.currentUser = _User('other');
    expect(service.publishesPresence, isFalse);
    service.hydrateOnlineStatusVisibility();
    expect(service.publishesPresence, isFalse);
  });

  test('going hidden marks every online device offline', () async {
    db.presence = {
      'laptop': {'isOnline': true, 'lastSeen': 1},
      'tablet': {'isOnline': false, 'lastSeen': 1},
    };
    await service.setShareOnlineStatus(false);
    expect(service.publishesPresence, isFalse);
    expect(db.updates, [
      {'laptop/isOnline': false}
    ]);

    // The laptop came online again: the unchanged choice still hides it.
    await service.setShareOnlineStatus(false);
    expect(db.updates, hasLength(2));
  });
}
