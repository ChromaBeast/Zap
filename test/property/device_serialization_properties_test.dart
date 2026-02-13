import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'dart:math';

/// Property-based test for device model serialization
/// Feature: unishare-testing, Property 4: Device Model Serialization Round-Trip
/// **Validates: Requirements 3.5**
void main() {
  group('Device Model Serialization Properties', () {
    test('serialization and deserialization preserve all device fields', () {
      final random = Random(42); // Seed for reproducibility
      
      // Run 100 iterations with randomly generated device data
      for (int i = 0; i < 100; i++) {
        // Generate random device
        final device = _generateRandomDevice(random, i);
        
        // Serialize to JSON
        final json = device.toJson();
        
        // Deserialize back
        final deserialized = DeviceModel.fromJson(device.id, json);
        
        // Verify all fields are preserved
        expect(deserialized.id, device.id,
            reason: 'id should be preserved after round-trip');
        expect(deserialized.name, device.name,
            reason: 'name should be preserved after round-trip');
        expect(deserialized.os, device.os,
            reason: 'os should be preserved after round-trip');
        expect(deserialized.lastSeen.millisecondsSinceEpoch, 
            device.lastSeen.millisecondsSinceEpoch,
            reason: 'lastSeen should be preserved after round-trip');
        expect(deserialized.isOnline, device.isOnline,
            reason: 'isOnline should be preserved after round-trip');
        expect(deserialized.ipAddress, device.ipAddress,
            reason: 'ipAddress should be preserved after round-trip');
        expect(deserialized.sharingPort, device.sharingPort,
            reason: 'sharingPort should be preserved after round-trip');
        expect(deserialized.sharedFileName, device.sharedFileName,
            reason: 'sharedFileName should be preserved after round-trip');
      }
    });

    test('serialization handles null optional fields correctly', () {
      final random = Random(123);
      
      for (int i = 0; i < 100; i++) {
        // Generate device with some null optional fields
        final device = _generateRandomDeviceWithNulls(random, i);
        
        // Serialize and deserialize
        final json = device.toJson();
        final deserialized = DeviceModel.fromJson(device.id, json);
        
        // Verify all fields match, including nulls
        expect(deserialized.id, device.id);
        expect(deserialized.name, device.name);
        expect(deserialized.os, device.os);
        expect(deserialized.lastSeen.millisecondsSinceEpoch, 
            device.lastSeen.millisecondsSinceEpoch);
        expect(deserialized.isOnline, device.isOnline);
        expect(deserialized.ipAddress, device.ipAddress);
        expect(deserialized.sharingPort, device.sharingPort);
        expect(deserialized.sharedFileName, device.sharedFileName);
      }
    });

    test('serialization handles special characters in string fields', () {
      final specialCases = [
        DeviceModel(
          id: 'device-with-special-chars-!@#\$%',
          name: 'Device with émojis 🎉 and spëcial chars',
          os: 'Linux-Ubuntu-22.04',
          lastSeen: DateTime(2024, 1, 15, 10, 30, 45),
          isOnline: true,
          ipAddress: '192.168.1.100',
          sharingPort: 8080,
          sharedFileName: 'file with spaces & special.txt',
        ),
        DeviceModel(
          id: 'device-with-quotes-"\'',
          name: 'Device with "quotes" and \'apostrophes\'',
          os: 'Windows 11',
          lastSeen: DateTime(2024, 2, 20, 14, 15, 30),
          isOnline: false,
          ipAddress: null,
          sharingPort: null,
          sharedFileName: null,
        ),
        DeviceModel(
          id: 'device-with-newlines-\n-and-tabs-\t',
          name: 'Device\nwith\nnewlines',
          os: 'macOS\tSonoma',
          lastSeen: DateTime(2024, 3, 10, 8, 0, 0),
          isOnline: true,
          ipAddress: '10.0.0.1',
          sharingPort: 9090,
          sharedFileName: 'file\twith\ttabs.pdf',
        ),
      ];

      for (final device in specialCases) {
        final json = device.toJson();
        final deserialized = DeviceModel.fromJson(device.id, json);
        
        expect(deserialized.id, device.id);
        expect(deserialized.name, device.name);
        expect(deserialized.os, device.os);
        expect(deserialized.lastSeen.millisecondsSinceEpoch, 
            device.lastSeen.millisecondsSinceEpoch);
        expect(deserialized.isOnline, device.isOnline);
        expect(deserialized.ipAddress, device.ipAddress);
        expect(deserialized.sharingPort, device.sharingPort);
        expect(deserialized.sharedFileName, device.sharedFileName);
      }
    });

    test('serialization handles empty strings correctly', () {
      final device = DeviceModel(
        id: '',
        name: '',
        os: '',
        lastSeen: DateTime(2024, 1, 1),
        isOnline: false,
        ipAddress: '',
        sharingPort: 0,
        sharedFileName: '',
      );

      final json = device.toJson();
      final deserialized = DeviceModel.fromJson(device.id, json);
      
      expect(deserialized.id, device.id);
      expect(deserialized.name, device.name);
      expect(deserialized.os, device.os);
      expect(deserialized.lastSeen.millisecondsSinceEpoch, 
          device.lastSeen.millisecondsSinceEpoch);
      expect(deserialized.isOnline, device.isOnline);
      expect(deserialized.ipAddress, device.ipAddress);
      expect(deserialized.sharingPort, device.sharingPort);
      expect(deserialized.sharedFileName, device.sharedFileName);
    });

    test('serialization handles very long strings', () {
      final random = Random(456);
      
      for (int i = 0; i < 20; i++) {
        final longString = _generateRandomString(random, 1000 + i * 100);
        final device = DeviceModel(
          id: longString,
          name: longString,
          os: longString.substring(0, 100),
          lastSeen: DateTime.now(),
          isOnline: random.nextBool(),
          ipAddress: '192.168.${random.nextInt(256)}.${random.nextInt(256)}',
          sharingPort: random.nextInt(65535),
          sharedFileName: longString,
        );

        final json = device.toJson();
        final deserialized = DeviceModel.fromJson(device.id, json);
        
        expect(deserialized.id, device.id);
        expect(deserialized.name, device.name);
        expect(deserialized.os, device.os);
        expect(deserialized.lastSeen.millisecondsSinceEpoch, 
            device.lastSeen.millisecondsSinceEpoch);
        expect(deserialized.isOnline, device.isOnline);
        expect(deserialized.ipAddress, device.ipAddress);
        expect(deserialized.sharingPort, device.sharingPort);
        expect(deserialized.sharedFileName, device.sharedFileName);
      }
    });

    test('serialization handles boundary values for numeric fields', () {
      final boundaryCases = [
        DeviceModel(
          id: 'device-min-port',
          name: 'Device with min port',
          os: 'Linux',
          lastSeen: DateTime.fromMillisecondsSinceEpoch(0),
          isOnline: true,
          ipAddress: '0.0.0.0',
          sharingPort: 0,
          sharedFileName: 'file.txt',
        ),
        DeviceModel(
          id: 'device-max-port',
          name: 'Device with max port',
          os: 'Windows',
          lastSeen: DateTime.fromMillisecondsSinceEpoch(8640000000000000),
          isOnline: false,
          ipAddress: '255.255.255.255',
          sharingPort: 65535,
          sharedFileName: 'file.txt',
        ),
      ];

      for (final device in boundaryCases) {
        final json = device.toJson();
        final deserialized = DeviceModel.fromJson(device.id, json);
        
        expect(deserialized.id, device.id);
        expect(deserialized.name, device.name);
        expect(deserialized.os, device.os);
        expect(deserialized.lastSeen.millisecondsSinceEpoch, 
            device.lastSeen.millisecondsSinceEpoch);
        expect(deserialized.isOnline, device.isOnline);
        expect(deserialized.ipAddress, device.ipAddress);
        expect(deserialized.sharingPort, device.sharingPort);
        expect(deserialized.sharedFileName, device.sharedFileName);
      }
    });

    test('serialization handles various timestamp values', () {
      final random = Random(789);
      final now = DateTime.now().millisecondsSinceEpoch;
      
      for (int i = 0; i < 100; i++) {
        // Generate random timestamps within a reasonable range
        // Use current time +/- random offset (up to 30 days)
        final maxOffset = 30 * 24 * 60 * 60 * 1000; // 30 days in milliseconds
        final offset = random.nextInt(maxOffset);
        final timestamp = now - offset;
        final device = DeviceModel(
          id: 'device-$i',
          name: 'Device $i',
          os: 'TestOS',
          lastSeen: DateTime.fromMillisecondsSinceEpoch(timestamp),
          isOnline: random.nextBool(),
        );

        final json = device.toJson();
        final deserialized = DeviceModel.fromJson(device.id, json);
        
        expect(deserialized.lastSeen.millisecondsSinceEpoch, 
            device.lastSeen.millisecondsSinceEpoch,
            reason: 'timestamp $timestamp should be preserved');
      }
    });
  });
}

/// Generates random device for property testing
DeviceModel _generateRandomDevice(Random random, int seed) {
  final platforms = ['Android', 'iOS', 'Windows', 'macOS', 'Linux'];
  
  return DeviceModel(
    id: 'device-${random.nextInt(1000000)}-$seed',
    name: 'Device ${random.nextInt(10000)}',
    os: platforms[random.nextInt(platforms.length)],
    lastSeen: DateTime.fromMillisecondsSinceEpoch(
      DateTime.now().millisecondsSinceEpoch - random.nextInt(86400000)
    ),
    isOnline: random.nextBool(),
    ipAddress: random.nextBool()
        ? '${random.nextInt(256)}.${random.nextInt(256)}.${random.nextInt(256)}.${random.nextInt(256)}'
        : null,
    sharingPort: random.nextBool() ? random.nextInt(65535) : null,
    sharedFileName: random.nextBool() 
        ? 'file${random.nextInt(1000)}.${_randomExtension(random)}'
        : null,
  );
}

/// Generates random device with potential null values
DeviceModel _generateRandomDeviceWithNulls(Random random, int seed) {
  final platforms = ['Android', 'iOS', 'Windows', 'macOS', 'Linux', 'unknown'];
  
  return DeviceModel(
    id: 'device-${random.nextInt(1000000)}-$seed',
    name: random.nextBool() ? 'Device ${random.nextInt(10000)}' : 'Unknown Device',
    os: platforms[random.nextInt(platforms.length)],
    lastSeen: DateTime.fromMillisecondsSinceEpoch(
      DateTime.now().millisecondsSinceEpoch - random.nextInt(86400000)
    ),
    isOnline: random.nextBool(),
    ipAddress: random.nextBool()
        ? '${random.nextInt(256)}.${random.nextInt(256)}.${random.nextInt(256)}.${random.nextInt(256)}'
        : null,
    sharingPort: random.nextBool() ? random.nextInt(65535) : null,
    sharedFileName: random.nextBool() 
        ? 'file${random.nextInt(1000)}.${_randomExtension(random)}'
        : null,
  );
}

/// Generates a random string of specified length
String _generateRandomString(Random random, int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
}

/// Generates a random file extension
String _randomExtension(Random random) {
  const extensions = ['txt', 'pdf', 'jpg', 'png', 'mp4', 'zip', 'doc', 'xlsx'];
  return extensions[random.nextInt(extensions.length)];
}
