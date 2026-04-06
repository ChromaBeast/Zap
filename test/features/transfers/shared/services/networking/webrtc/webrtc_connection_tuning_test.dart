import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

void main() {
  group('WebRTC connection tuning', () {
    test('uses a larger ICE candidate pool for LAN-optimized attempts', () {
      expect(
        webRtcIceCandidatePoolSizeForProfile(
          WebRTCConnectionProfile.lanOptimized,
        ),
        16,
      );
      expect(
        webRtcIceCandidatePoolSizeForProfile(
          WebRTCConnectionProfile.balanced,
        ),
        4,
      );
      expect(
        webRtcIceCandidatePoolSizeForProfile(
          WebRTCConnectionProfile.relayOptimized,
        ),
        2,
      );
    });

    test('builds machine-usable phase telemetry maps', () {
      final telemetry = buildWebRTCPhaseTelemetry(
        phase: 'connect_configuration_built',
        elapsedMs: 7,
        cacheHit: true,
        cacheAgeMs: 1200,
        turnServerGroup: 'bundled_turn_only',
        turnRegion: 'asia',
        turnUrlCount: 3,
        iceCandidatePoolSize: 16,
        iceTransportPolicy: 'all',
        forceRelay: false,
        allowPrivateHostCandidates: true,
        connectionProfile: 'lanOptimized',
      );

      expect(telemetry['phase'], 'connect_configuration_built');
      expect(telemetry['elapsedMs'], 7);
      expect(telemetry['cacheHit'], isTrue);
      expect(telemetry['cacheAgeMs'], 1200);
      expect(telemetry['turnServerGroup'], 'bundled_turn_only');
      expect(telemetry['turnRegion'], 'asia');
      expect(telemetry['turnUrlCount'], 3);
      expect(telemetry['iceCandidatePoolSize'], 16);
      expect(telemetry['iceTransportPolicy'], 'all');
      expect(telemetry['forceRelay'], isFalse);
      expect(telemetry['allowPrivateHostCandidates'], isTrue);
      expect(telemetry['connectionProfile'], 'lanOptimized');
    });

    test('captures connection wait timing and state cleanly', () {
      final telemetry = buildWebRTCPhaseTelemetry(
        phase: 'wait_open_completed',
        elapsedMs: 83,
        timeoutSeconds: 30,
        peerState: 'RTCPeerConnectionStateConnected',
        iceState: 'RTCIceConnectionStateConnected',
        dataChannelState: 'RTCDataChannelStateOpen',
      );

      expect(telemetry['phase'], 'wait_open_completed');
      expect(telemetry['elapsedMs'], 83);
      expect(telemetry['timeoutSeconds'], 30);
      expect(telemetry['peerState'], 'RTCPeerConnectionStateConnected');
      expect(telemetry['iceState'], 'RTCIceConnectionStateConnected');
      expect(telemetry['dataChannelState'], 'RTCDataChannelStateOpen');
    });
  });
}
