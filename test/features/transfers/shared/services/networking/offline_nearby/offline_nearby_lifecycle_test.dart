import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../../../shared/get_storage_test_support.dart';

class _Auth extends Mock implements AuthService {}

class _Device extends Mock implements DeviceService {}

class _SecureStorage extends Mock implements SecureStorageService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LocalNearbyService service;
  late LocalNearbyPeer peer;
  setUpAll(() async {
    await initTestStorage('offline_nearby_lifecycle');
    await GetStorage.init();
  });
  setUp(() {
    // A lease left by an earlier bundled file would skip the pause path.
    ForegroundServiceManager.resetForTesting();
    Zap.reset();
    Zap.put<SecureStorageService>(_SecureStorage());
    service = LocalNearbyService(auth: _Auth(), deviceService: _Device());
    peer = LocalNearbyPeer(
      uid: 'user',
      displayName: 'Laptop',
      deviceId: 'device',
      publicKey: 'key',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      address: '192.168.1.2',
      port: 41541,
      visibility: 'nearby',
    );
    service.nearbyPeers.value = [peer];
  });
  tearDown(() {
    service.onClose();
    Zap.reset();
  });

  test('inactive permission prompt preserves discovered LAN peers', () async {
    service.didChangeAppLifecycleState(AppLifecycleState.inactive);
    await Future<void>.delayed(Duration.zero);
    expect(service.nearbyPeers.value, [peer]);
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(service.nearbyPeers.value, [peer]);
  });

  for (final state in [AppLifecycleState.paused, AppLifecycleState.detached]) {
    test('$state clears stale peers when transport pauses', () async {
      service.didChangeAppLifecycleState(state);
      await Future<void>.delayed(Duration.zero);
      expect(service.nearbyPeers.value, isEmpty);
    });
  }
}
