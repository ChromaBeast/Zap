import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/repositories/device_repository.dart';

/// Firebase Realtime Database implementation of DeviceRepository.
class FirebaseDeviceRepository implements DeviceRepository {
  final FirebaseDatabase _db;

  FirebaseDeviceRepository({FirebaseDatabase? db})
      : _db = db ?? FirebaseDatabase.instance;

  @override
  Stream<List<DeviceModel>> getDevicesStream(
      String userId, String? excludeDeviceId) {
    return _db.ref('users/$userId/devices').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return <DeviceModel>[];

      final devices = data.entries
          .map((e) => DeviceModel.fromJson(
              e.key as String, e.value as Map<dynamic, dynamic>))
          .where((device) => device.id != excludeDeviceId)
          .toList();

      // Sort by last seen (most recent first)
      devices.sort((a, b) => b.lastSeen.compareTo(a.lastSeen));
      return devices;
    });
  }

  @override
  Future<void> upsertDevice(
      String userId, String deviceId, DeviceRegistrationRecord record) async {
    final ref = _db.ref('users/$userId/devices/$deviceId');
    await ref.update(record.publicData);
    if (record.privateData.isNotEmpty) {
      await ref.child('private').update(record.privateData);
    }
    await _db
        .ref('presence/$userId/$deviceId')
        .update(record.presence.toJson());
  }

  @override
  Future<void> setupDisconnectHandler(String userId, String deviceId) async {
    await _db.ref('users/$userId/devices/$deviceId').onDisconnect().update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
    await _db.ref('presence/$userId/$deviceId').onDisconnect().update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }

  @override
  Future<void> updateSharingStatus(
      String userId, String deviceId, int? port, String? fileName) async {
    await _db.ref('users/$userId/devices/$deviceId').update({
      'sharingPort': port,
      'sharedFileName': fileName,
    });
  }

  @override
  Future<void> updateFcmToken(
      String userId, String deviceId, String token) async {
    await _db.ref('users/$userId/devices/$deviceId').update({
      'fcmToken': token,
    });
  }
}
