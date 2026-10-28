import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/device_model.dart';

DeviceModel _device({
  String os = 'android',
  Duration age = Duration.zero,
  bool online = false,
  DateTime? appRemovedAt,
}) =>
    DeviceModel(
      id: 'd',
      name: 'Device',
      os: os,
      lastSeen: DateTime.now().subtract(age),
      isOnline: online,
      appRemovedAt: appRemovedAt,
    );

void main() {
  group('isInstalledAppDevice', () {
    test('accepts recently seen app installations on every platform', () {
      for (final os in ['android', 'iOS', 'Windows', 'macos', 'linux']) {
        expect(
            _device(os: os, age: const Duration(days: 3)).isInstalledAppDevice,
            isTrue,
            reason: os);
      }
    });

    test('rejects installations the backend marked as uninstalled', () {
      expect(
          _device(online: true, appRemovedAt: DateTime.now())
              .isInstalledAppDevice,
          isFalse);
    });

    test('rejects installations not seen within the installed TTL', () {
      expect(
          _device(age: DeviceModel.installedTTL + const Duration(days: 1))
              .isInstalledAppDevice,
          isFalse);
    });

    test('rejects unknown platforms and closed browser sessions', () {
      expect(_device(os: 'unknown').isInstalledAppDevice, isFalse);
      expect(_device(os: 'web').isInstalledAppDevice, isFalse);
      expect(_device(os: 'web', online: true).isInstalledAppDevice, isTrue);
    });
  });

  test('fromJson reads the private uninstall mark', () {
    final device = DeviceModel.fromJson('d', {
      'name': 'Phone',
      'os': 'android',
      'lastSeen': DateTime.now().millisecondsSinceEpoch,
      'isOnline': false,
      'private': {'appRemovedAt': 1700000000000},
    });
    expect(device.appRemovedAt,
        DateTime.fromMillisecondsSinceEpoch(1700000000000));
    expect(device.isInstalledAppDevice, isFalse);
  });
}
