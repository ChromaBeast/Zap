import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';

void main() {
  test('LanDiscoveredEndpoint cacheKey combines owner and device id', () {
    final endpoint = LanDiscoveredEndpoint(
      serviceName: 'svc',
      host: '127.0.0.1',
      port: 1111,
      deviceId: 'dev-1',
      ownerUid: 'owner-1',
      version: 1,
      displayName: 'Device',
      discoveredAt: DateTime.fromMillisecondsSinceEpoch(1),
    );

    expect(endpoint.cacheKey, 'owner-1::dev-1');
  });

  test('LanDiscoveredEndpoint toJson/fromJson roundtrip preserves fields', () {
    final now = DateTime.now();
    final endpoint = LanDiscoveredEndpoint(
      serviceName: 'AppResources-test',
      host: '192.168.1.5',
      port: 12345,
      deviceId: 'device-abc',
      ownerUid: 'user-xyz',
      version: 2,
      displayName: 'My Device',
      discoveredAt: now,
    );

    final json = endpoint.toJson();
    final restored = LanDiscoveredEndpoint.fromJson(json);

    expect(restored.serviceName, endpoint.serviceName);
    expect(restored.host, endpoint.host);
    expect(restored.port, endpoint.port);
    expect(restored.deviceId, endpoint.deviceId);
    expect(restored.ownerUid, endpoint.ownerUid);
    expect(restored.version, endpoint.version);
    expect(restored.displayName, endpoint.displayName);
    // Allow small delta for millisecond precision roundtrip
    expect(restored.discoveredAt.millisecondsSinceEpoch,
        endpoint.discoveredAt.millisecondsSinceEpoch);
  });

  test('LanDiscoveredEndpoint.fromJson applies safe defaults', () {
    final endpoint = LanDiscoveredEndpoint.fromJson(const <String, dynamic>{});

    expect(endpoint.serviceName, 'AppResources LAN');
    expect(endpoint.host, '');
    expect(endpoint.port, 0);
    expect(endpoint.deviceId, '');
    expect(endpoint.ownerUid, '');
    expect(endpoint.version, 1);
    expect(endpoint.displayName, 'AppResources LAN');
    expect(endpoint.discoveredAt.millisecondsSinceEpoch, 0);
  });
}
