import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/models/device_model.dart';

void main() {
  group('DeviceModel', () {
    final now = DateTime.now();
    final testJson = {
      'name': 'Test Device',
      'os': 'android',
      'lastSeen': now.millisecondsSinceEpoch,
      'isOnline': true,
      'ipAddress': '192.168.1.1',
      'sharingPort': 8080,
      'sharedFileName': 'test.txt',
    };

    test('fromJson should create a valid DeviceModel', () {
      final model = DeviceModel.fromJson('device-123', testJson);

      expect(model.id, 'device-123');
      expect(model.name, 'Test Device');
      expect(model.os, 'android');
      expect(model.lastSeen.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
      expect(model.isOnline, true);
      expect(model.ipAddress, '192.168.1.1');
      expect(model.sharingPort, 8080);
      expect(model.sharedFileName, 'test.txt');
    });

    test('toJson should return a valid map', () {
      final model = DeviceModel(
        id: 'device-123',
        name: 'Test Device',
        os: 'android',
        lastSeen: now,
        isOnline: true,
        ipAddress: '192.168.1.1',
        sharingPort: 8080,
        sharedFileName: 'test.txt',
      );

      final json = model.toJson();

      expect(json['id'], 'device-123');
      expect(json['name'], 'Test Device');
      expect(json['os'], 'android');
      expect(json['lastSeen'], now.millisecondsSinceEpoch);
      expect(json['isOnline'], true);
      expect(json['ipAddress'], '192.168.1.1');
      expect(json['sharingPort'], 8080);
      expect(json['sharedFileName'], 'test.txt');
    });

    test('isRecentlyActive should return true if online and seen recently', () {
      final model = DeviceModel(
        id: '1',
        name: 'Device',
        os: 'ios',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 30)),
        isOnline: true,
      );
      expect(model.isRecentlyActive, isTrue);
    });

    test('isRecentlyActive should return false if offline', () {
      final model = DeviceModel(
        id: '1',
        name: 'Device',
        os: 'ios',
        lastSeen: DateTime.now(),
        isOnline: false,
      );
      expect(model.isRecentlyActive, isFalse);
    });

    test('isRecentlyActive should return false if seen too long ago', () {
      final model = DeviceModel(
        id: '1',
        name: 'Device',
        os: 'ios',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 61)),
        isOnline: true,
      );
      expect(model.isRecentlyActive, isFalse);
    });
  });
}
