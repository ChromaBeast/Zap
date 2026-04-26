import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';

import '../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late TransferFeatureFlagsService service;

  setUp(() async {
    storage = await initTestStorage(
      'transfer_feature_flags_service_test',
    );
    service = TransferFeatureFlagsService(storage: storage);
    service.onInit();
  });

  group('TransferFeatureFlagsService', () {
    test('loads default flags when storage is empty', () {
      expect(service.snapshot.adaptiveChunkSizingEnabled, isFalse);
      expect(service.snapshot.transportPacingEnabled, isFalse);
      expect(service.snapshot.routeWarmupEnabled, isFalse);
      expect(service.snapshot.nsdEndpointScoringEnabled, isFalse);
      expect(service.snapshot.deviceIdentityKeysEnabled, isFalse);
      expect(service.snapshot.authenticatedLanHandshakeEnabled, isFalse);
      expect(service.snapshot.strictRemoteE2eeEnabled, isFalse);
      expect(service.snapshot.anomalyDetectionEnabled, isFalse);
      expect(service.snapshot.advancedHistoryEnabled, isFalse);
      expect(service.snapshot.scheduledSendV2Enabled, isFalse);
      expect(service.snapshot.friendInsightsEnabled, isFalse);
    });

    test('persists updated flags and restores them in a new service instance',
        () async {
      await service.update(
        adaptiveChunkSizingEnabled: true,
        transportPacingEnabled: true,
        routeWarmupEnabled: true,
        nsdEndpointScoringEnabled: true,
        deviceIdentityKeysEnabled: true,
        authenticatedLanHandshakeEnabled: true,
        strictRemoteE2eeEnabled: true,
        anomalyDetectionEnabled: true,
        advancedHistoryEnabled: true,
        scheduledSendV2Enabled: true,
        friendInsightsEnabled: true,
      );

      final restored = TransferFeatureFlagsService(storage: storage);
      restored.onInit();

      expect(restored.snapshot.adaptiveChunkSizingEnabled, isTrue);
      expect(restored.snapshot.transportPacingEnabled, isTrue);
      expect(restored.snapshot.routeWarmupEnabled, isTrue);
      expect(restored.snapshot.nsdEndpointScoringEnabled, isTrue);
      expect(restored.snapshot.deviceIdentityKeysEnabled, isTrue);
      expect(restored.snapshot.authenticatedLanHandshakeEnabled, isTrue);
      expect(restored.snapshot.strictRemoteE2eeEnabled, isTrue);
      expect(restored.snapshot.anomalyDetectionEnabled, isTrue);
      expect(restored.snapshot.advancedHistoryEnabled, isTrue);
      expect(restored.snapshot.scheduledSendV2Enabled, isTrue);
      expect(restored.snapshot.friendInsightsEnabled, isTrue);
    });

    test('updates only provided fields and preserves the rest', () async {
      await service.update(
        routeWarmupEnabled: true,
        strictRemoteE2eeEnabled: true,
      );

      expect(service.snapshot.routeWarmupEnabled, isTrue);
      expect(service.snapshot.strictRemoteE2eeEnabled, isTrue);
      expect(service.snapshot.adaptiveChunkSizingEnabled, isFalse);
      expect(service.snapshot.transportPacingEnabled, isFalse);
      expect(service.snapshot.nsdEndpointScoringEnabled, isFalse);
      expect(service.snapshot.deviceIdentityKeysEnabled, isFalse);
      expect(service.snapshot.authenticatedLanHandshakeEnabled, isFalse);
      expect(service.snapshot.anomalyDetectionEnabled, isFalse);
      expect(service.snapshot.advancedHistoryEnabled, isFalse);
      expect(service.snapshot.scheduledSendV2Enabled, isFalse);
      expect(service.snapshot.friendInsightsEnabled, isFalse);

      await service.update(
        transportPacingEnabled: true,
        strictRemoteE2eeEnabled: false,
      );

      expect(service.snapshot.routeWarmupEnabled, isTrue);
      expect(service.snapshot.transportPacingEnabled, isTrue);
      expect(service.snapshot.strictRemoteE2eeEnabled, isFalse);
      expect(service.snapshot.adaptiveChunkSizingEnabled, isFalse);
      expect(service.snapshot.nsdEndpointScoringEnabled, isFalse);
      expect(service.snapshot.deviceIdentityKeysEnabled, isFalse);
      expect(service.snapshot.authenticatedLanHandshakeEnabled, isFalse);
      expect(service.snapshot.anomalyDetectionEnabled, isFalse);
      expect(service.snapshot.advancedHistoryEnabled, isFalse);
      expect(service.snapshot.scheduledSendV2Enabled, isFalse);
      expect(service.snapshot.friendInsightsEnabled, isFalse);
    });

    test('can reset all flags back to defaults', () async {
      await service.update(
        adaptiveChunkSizingEnabled: true,
        transportPacingEnabled: true,
        routeWarmupEnabled: true,
        nsdEndpointScoringEnabled: true,
        deviceIdentityKeysEnabled: true,
        authenticatedLanHandshakeEnabled: true,
        strictRemoteE2eeEnabled: true,
        anomalyDetectionEnabled: true,
        advancedHistoryEnabled: true,
        scheduledSendV2Enabled: true,
        friendInsightsEnabled: true,
      );

      await service.resetToDefaults();

      expect(service.snapshot.adaptiveChunkSizingEnabled, isFalse);
      expect(service.snapshot.transportPacingEnabled, isFalse);
      expect(service.snapshot.routeWarmupEnabled, isFalse);
      expect(service.snapshot.nsdEndpointScoringEnabled, isFalse);
      expect(service.snapshot.deviceIdentityKeysEnabled, isFalse);
      expect(service.snapshot.authenticatedLanHandshakeEnabled, isFalse);
      expect(service.snapshot.strictRemoteE2eeEnabled, isFalse);
      expect(service.snapshot.anomalyDetectionEnabled, isFalse);
      expect(service.snapshot.advancedHistoryEnabled, isFalse);
      expect(service.snapshot.scheduledSendV2Enabled, isFalse);
      expect(service.snapshot.friendInsightsEnabled, isFalse);

      final restored = TransferFeatureFlagsService(storage: storage);
      restored.onInit();

      expect(restored.snapshot.adaptiveChunkSizingEnabled, isFalse);
      expect(restored.snapshot.transportPacingEnabled, isFalse);
      expect(restored.snapshot.routeWarmupEnabled, isFalse);
      expect(restored.snapshot.nsdEndpointScoringEnabled, isFalse);
      expect(restored.snapshot.deviceIdentityKeysEnabled, isFalse);
      expect(restored.snapshot.authenticatedLanHandshakeEnabled, isFalse);
      expect(restored.snapshot.strictRemoteE2eeEnabled, isFalse);
      expect(restored.snapshot.anomalyDetectionEnabled, isFalse);
      expect(restored.snapshot.advancedHistoryEnabled, isFalse);
      expect(restored.snapshot.scheduledSendV2Enabled, isFalse);
      expect(restored.snapshot.friendInsightsEnabled, isFalse);
    });

    test('exposes a stable json snapshot of the active flags', () async {
      await service.update(
        adaptiveChunkSizingEnabled: true,
        routeWarmupEnabled: true,
        strictRemoteE2eeEnabled: true,
      );

      expect(service.snapshot.toJson(), {
        'adaptiveChunkSizingEnabled': true,
        'transportPacingEnabled': false,
        'routeWarmupEnabled': true,
        'nsdEndpointScoringEnabled': false,
        'deviceIdentityKeysEnabled': false,
        'authenticatedLanHandshakeEnabled': false,
        'strictRemoteE2eeEnabled': true,
        'anomalyDetectionEnabled': false,
        'advancedHistoryEnabled': false,
        'scheduledSendV2Enabled': false,
        'friendInsightsEnabled': false,
      });
    });

    test('recognizes roadmap feature flag keys', () async {
      await service.update(
        advancedHistoryEnabled: true,
        scheduledSendV2Enabled: true,
        friendInsightsEnabled: true,
      );

      expect(service.isEnabled(TransferFeatureFlagsService.advancedHistoryKey),
          isTrue);
      expect(service.isEnabled(TransferFeatureFlagsService.scheduledSendV2Key),
          isTrue);
      expect(service.isEnabled(TransferFeatureFlagsService.friendInsightsKey),
          isTrue);
      expect(service.enabledKeys, contains('advancedHistoryEnabled'));
      expect(service.enabledKeys, contains('scheduledSendV2Enabled'));
      expect(service.enabledKeys, contains('friendInsightsEnabled'));
    });
  });
}
