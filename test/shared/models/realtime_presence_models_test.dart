import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/shared/models/realtime_presence_models.dart';

void main() {
  group('DiscoveryWindowPayload', () {
    test('preserves WebRTC readiness metadata through json', () {
      const payload = DiscoveryWindowPayload(
        uid: 'user-1',
        displayName: 'Alice',
        deviceId: 'device-1',
        expiresAtMs: 100,
        networkHintHash: 'network-a',
        openedAtMs: 50,
        webrtcReadyAtMs: 75,
        webrtcProtocolVersion: 1,
        supportsCandidateBatching: true,
      );

      final decoded = DiscoveryWindowPayload.fromMap(payload.toJson());

      expect(decoded.uid, 'user-1');
      expect(decoded.webrtcReadyAtMs, 75);
      expect(decoded.webrtcProtocolVersion, 1);
      expect(decoded.supportsCandidateBatching, isTrue);
    });
  });
}
