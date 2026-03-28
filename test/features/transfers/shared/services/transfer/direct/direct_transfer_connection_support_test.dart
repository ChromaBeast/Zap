import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_connection_support.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';

void main() {
  group('buildDirectTransferAttempts', () {
    test('prefers local direct then relay on the same network', () {
      final attempts = buildDirectTransferAttempts(
        target: _target(),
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

    test('uses balanced direct then relay off-lan', () {
      final attempts = buildDirectTransferAttempts(
        target: _target(),
        routePlan: _routePlan(sameLocalNetwork: false),
        overrideMode: TransferTransportOverride.auto,
      );

      expect(attempts.first.forceRelay, isFalse);
      expect(
        attempts.first.connectionProfile,
        WebRTCConnectionProfile.balanced,
      );
      expect(attempts.last.forceRelay, isTrue);
    });

    test('tries relay first when the target prefers relay', () {
      final attempts = buildDirectTransferAttempts(
        target: _target(preference: DirectTransferPreference.preferRelay),
        routePlan: _routePlan(sameLocalNetwork: false),
        overrideMode: TransferTransportOverride.auto,
      );

      expect(attempts.first.forceRelay, isTrue);
      expect(attempts.last.forceRelay, isFalse);
    });

    test('honors hard transport overrides', () {
      final forceDirect = buildDirectTransferAttempts(
        target: _target(),
        routePlan: _routePlan(sameLocalNetwork: false),
        overrideMode: TransferTransportOverride.forceDirect,
      );
      final forceRelay = buildDirectTransferAttempts(
        target: _target(),
        routePlan: _routePlan(sameLocalNetwork: false),
        overrideMode: TransferTransportOverride.forceRelay,
      );

      expect(forceDirect, hasLength(1));
      expect(forceDirect.single.forceRelay, isFalse);
      expect(forceRelay, hasLength(1));
      expect(forceRelay.single.forceRelay, isTrue);
    });
  });
}

DirectTransferTarget _target({
  DirectTransferPreference preference = DirectTransferPreference.auto,
}) =>
    DirectTransferTarget(
      recipientUid: 'user-2',
      recipientDeviceId: 'device-2',
      displayName: 'Target Device',
      preference: preference,
    );

DirectTransferRoutePlan _routePlan({
  required bool sameLocalNetwork,
}) =>
    DirectTransferRoutePlan(
      sameLocalNetwork: sameLocalNetwork,
      allowPrivateHostCandidates: sameLocalNetwork,
      effectivePreference: sameLocalNetwork
          ? WebRTCTransportPreference.preferDirect
          : WebRTCTransportPreference.preferDirect,
      connectionProfile: sameLocalNetwork
          ? WebRTCConnectionProfile.lanOptimized
          : WebRTCConnectionProfile.balanced,
    );
