import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_connection_support.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_route_planner.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';

void main() {
  group('buildDirectTransferAttempts', () {
    test('prefers local direct then relay on the same network', () {
      final attempts = buildDirectTransferAttempts(
        routePlan: _routePlan(sameLocalNetwork: true),
        overrideMode: TransferTransportOverride.auto,
      );

      expect(attempts, hasLength(2));
      expect(attempts.first.forceRelay, isFalse);
      expect(
        attempts.first.connectionProfile,
        WebRTCConnectionProfile.lanOptimized,
      );
      expect(attempts.last.forceRelay, isTrue);
    });

    test('prefers relay first off-lan in auto mode', () {
      final attempts = buildDirectTransferAttempts(
        routePlan: _routePlan(sameLocalNetwork: false),
        overrideMode: TransferTransportOverride.auto,
      );

      expect(attempts.first.forceRelay, isTrue);
      expect(
        attempts.first.connectionProfile,
        WebRTCConnectionProfile.relayOptimized,
      );
      expect(attempts.last.forceRelay, isFalse);
    });

    test('tries relay first when the target prefers relay', () {
      final attempts = buildDirectTransferAttempts(
        routePlan: _routePlan(
          sameLocalNetwork: false,
          effectivePreference: WebRTCTransportPreference.preferRelay,
        ),
        overrideMode: TransferTransportOverride.auto,
      );

      expect(attempts.first.forceRelay, isTrue);
      expect(attempts.last.forceRelay, isFalse);
    });

    test('honors hard transport overrides', () {
      final forceDirect = buildDirectTransferAttempts(
        routePlan: _routePlan(sameLocalNetwork: false),
        overrideMode: TransferTransportOverride.forceDirect,
      );
      final forceRelay = buildDirectTransferAttempts(
        routePlan: _routePlan(sameLocalNetwork: false),
        overrideMode: TransferTransportOverride.forceRelay,
      );

      expect(forceDirect, hasLength(1));
      expect(forceDirect.single.forceRelay, isFalse);
      expect(forceRelay, hasLength(1));
      expect(forceRelay.single.forceRelay, isTrue);
    });
  });

  group('buildDirectTransferAttemptsForPlan', () {
    test('reuses the cached winning profile before rediscovery attempts', () {
      final routePlan = _routePlan(sameLocalNetwork: false);
      final cachedEntry = DirectTransferRouteCacheEntry(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        networkHintHash: null,
        sameLocalNetwork: false,
        allowPrivateHostCandidates: false,
        effectivePreference: WebRTCTransportPreference.preferRelay,
        connectionProfile: WebRTCConnectionProfile.balanced,
        forceRelay: false,
        recordedAt: DateTime.now(),
      );

      final attempts = buildDirectTransferAttemptsForPlan(
        routePlan: routePlan,
        overrideMode: TransferTransportOverride.auto,
        cachedEntry: cachedEntry,
      );

      expect(attempts, hasLength(2));
      expect(attempts.first.forceRelay, isFalse);
      expect(
          attempts.first.connectionProfile, WebRTCConnectionProfile.balanced);
      expect(attempts.last.forceRelay, isTrue);
      expect(attempts.last.connectionProfile,
          WebRTCConnectionProfile.relayOptimized);
    });
  });
}

DirectTransferRoutePlan _routePlan({
  required bool sameLocalNetwork,
  WebRTCTransportPreference? effectivePreference,
}) =>
    DirectTransferRoutePlan(
      sameLocalNetwork: sameLocalNetwork,
      allowPrivateHostCandidates: sameLocalNetwork,
      effectivePreference: effectivePreference ??
          (sameLocalNetwork
              ? WebRTCTransportPreference.preferDirect
              : WebRTCTransportPreference.preferRelay),
      connectionProfile: sameLocalNetwork
          ? WebRTCConnectionProfile.lanOptimized
          : (effectivePreference ?? WebRTCTransportPreference.preferRelay) ==
                  WebRTCTransportPreference.preferRelay
              ? WebRTCConnectionProfile.relayOptimized
              : WebRTCConnectionProfile.balanced,
    );
