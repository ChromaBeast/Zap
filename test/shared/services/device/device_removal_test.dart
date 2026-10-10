import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/device/device_service.dart';

class _User extends Fake implements User {
  _User(this.uid);
  @override
  final String uid;
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  User? currentUser = _User('owner');
}

class _Reference extends Fake implements DatabaseReference {
  final writes = <Map<String, Object?>>[];
  bool fail = false;
  @override
  Future<void> update(Map<String, Object?> value) async {
    if (fail) throw StateError('offline');
    writes.add(value);
  }
}

class _Database extends Fake implements FirebaseDatabase {
  final root = _Reference();
  @override
  DatabaseReference ref([String? path]) {
    expect(path, isNull);
    return root;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('removal atomically deletes device and presence for the owner',
      () async {
    final db = _Database();
    final service = DeviceService(db: db, auth: _Auth());
    expect(await service.removeDeviceById('old-id', expectedUserId: 'owner'),
        isTrue);
    expect(db.root.writes, [
      {
        'users/owner/devices/old-id': null,
        'presence/owner/old-id': null,
      }
    ]);
  });

  test('account change while confirming cannot remove another account device',
      () async {
    final db = _Database();
    final service = DeviceService(db: db, auth: _Auth());
    expect(
        await service.removeDeviceById('old-id', expectedUserId: 'old-owner'),
        isFalse);
    expect(db.root.writes, isEmpty);
  });

  test('signed-out removal does not write device data', () async {
    final db = _Database();
    final auth = _Auth()..currentUser = null;
    final service = DeviceService(db: db, auth: auth);
    expect(await service.removeDeviceById('old-id'), isFalse);
    expect(db.root.writes, isEmpty);
  });

  test('a failed database write reports failure', () async {
    final db = _Database();
    db.root.fail = true;
    final service = DeviceService(db: db, auth: _Auth());
    expect(await service.removeDeviceById('old-id'), isFalse);
    expect(db.root.writes, isEmpty);
  });
}
