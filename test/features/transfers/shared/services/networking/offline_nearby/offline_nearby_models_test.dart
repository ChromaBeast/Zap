import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_file_descriptor.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_presence_payload.dart';

void main() {
  test('file descriptor round-trips optional checksum', () {
    const descriptor = OfflineNearbyFileDescriptor(
      id: 'file-1',
      name: 'report.pdf',
      size: 42,
      sha256: 'abc',
    );

    expect(
      OfflineNearbyFileDescriptor.fromMap(descriptor.toMap()).toMap(),
      descriptor.toMap(),
    );
    expect(
      OfflineNearbyFileDescriptor.fromMap({'size': 2.9}).id,
      isEmpty,
    );
  });

  test('presence payload preserves raw map and applies defaults', () {
    final payload = OfflineNearbyPresencePayload.fromMap({
      'type': 'presence',
      'v': 2.0,
      'uid': 'user',
      'deviceId': 'desktop',
      'deviceName': 'Desk',
      'deviceType': 'windows',
      'publicKey': 'key',
      'visibility': 'nearby',
      'port': 41541,
      'expiresAt': 10,
      'extra': true,
    });

    expect(payload.version, 2);
    expect(payload.port, 41541);
    expect(payload.toMap()['extra'], true);

    final defaults = OfflineNearbyPresencePayload.fromMap({});
    expect(defaults.visibility, 'nearby');
    expect(defaults.port, 0);
  });

  test('peer exposes stable key and visibility/expiry state', () {
    final visible = LocalNearbyPeer(
      uid: 'u',
      displayName: 'Desk',
      deviceId: 'd',
      publicKey: 'key',
      expiresAt: DateTime.now().add(const Duration(minutes: 1)),
      address: '127.0.0.1',
      port: 1,
      visibility: 'nearby',
    );
    expect(visible.key, 'u::d::127.0.0.1::1');
    expect(visible.isNearbyVisible, isTrue);
    expect(visible.isExpired, isFalse);

    final expired = LocalNearbyPeer(
      uid: 'u',
      displayName: 'Desk',
      deviceId: 'd',
      publicKey: 'key',
      expiresAt: DateTime(2020),
      address: '127.0.0.1',
      port: 1,
      visibility: 'hidden',
    );
    expect(expired.isExpired, isTrue);
    expect(expired.isNearbyVisible, isFalse);
  });
}
