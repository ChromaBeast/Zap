import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_snapshot.dart';

export 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_snapshot.dart';

class TransferFeatureFlagsService extends AppResource {
  TransferFeatureFlagsService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _storageKey = 'transfer.featureFlags';

  static const String routeWarmupKey = TransferFeatureFlagKeys.routeWarmup;
  static const String adaptiveChunkSizingKey =
      TransferFeatureFlagKeys.adaptiveChunkSizing;
  static const String transportPacingKey =
      TransferFeatureFlagKeys.transportPacing;
  static const String nsdEndpointScoringKey =
      TransferFeatureFlagKeys.nsdEndpointScoring;
  static const String deviceIdentityKeysKey =
      TransferFeatureFlagKeys.deviceIdentityKeys;
  static const String authenticatedLanHandshakeKey =
      TransferFeatureFlagKeys.authenticatedLanHandshake;
  static const String strictRemoteE2eeKey =
      TransferFeatureFlagKeys.strictRemoteE2ee;
  static const String anomalyDetectionKey =
      TransferFeatureFlagKeys.anomalyDetection;
  static const String advancedHistoryKey =
      TransferFeatureFlagKeys.advancedHistory;
  static const String scheduledSendV2Key =
      TransferFeatureFlagKeys.scheduledSendV2;
  static const String friendInsightsKey =
      TransferFeatureFlagKeys.friendInsights;

  final GetStorage _storage;
  final AppSignal<TransferFeatureFlagsSnapshot> _snapshot =
      TransferFeatureFlagsSnapshot.defaults().signal;

  TransferFeatureFlagsSnapshot get snapshot => _snapshot.value;
  List<String> get enabledKeys => snapshot.enabledKeys;

  bool get routeWarmupEnabled => snapshot.routeWarmupEnabled;
  bool get adaptiveChunkSizingEnabled => snapshot.adaptiveChunkSizingEnabled;
  bool get transportPacingEnabled => snapshot.transportPacingEnabled;
  bool get nsdEndpointScoringEnabled => snapshot.nsdEndpointScoringEnabled;
  bool get deviceIdentityKeysEnabled => snapshot.deviceIdentityKeysEnabled;
  bool get authenticatedLanHandshakeEnabled =>
      snapshot.authenticatedLanHandshakeEnabled;
  bool get strictRemoteE2eeEnabled => snapshot.strictRemoteE2eeEnabled;
  bool get anomalyDetectionEnabled => snapshot.anomalyDetectionEnabled;
  bool get advancedHistoryEnabled => snapshot.advancedHistoryEnabled;
  bool get scheduledSendV2Enabled => snapshot.scheduledSendV2Enabled;
  bool get friendInsightsEnabled => snapshot.friendInsightsEnabled;

  @override
  void onInit() {
    super.onInit();
    _snapshot.value = _readSnapshot();
  }

  Map<String, dynamic> diagnosticsJson() {
    return {...snapshot.toJson(), 'enabledKeys': enabledKeys};
  }

  bool isEnabled(String key) {
    return switch (key) {
      routeWarmupKey => routeWarmupEnabled,
      adaptiveChunkSizingKey => adaptiveChunkSizingEnabled,
      transportPacingKey => transportPacingEnabled,
      nsdEndpointScoringKey => nsdEndpointScoringEnabled,
      deviceIdentityKeysKey => deviceIdentityKeysEnabled,
      authenticatedLanHandshakeKey => authenticatedLanHandshakeEnabled,
      strictRemoteE2eeKey => strictRemoteE2eeEnabled,
      anomalyDetectionKey => anomalyDetectionEnabled,
      advancedHistoryKey => advancedHistoryEnabled,
      scheduledSendV2Key => scheduledSendV2Enabled,
      friendInsightsKey => friendInsightsEnabled,
      _ => false,
    };
  }

  Future<void> resetToDefaults() {
    return _persist(TransferFeatureFlagsSnapshot.defaults());
  }

  Future<void> update({
    bool? routeWarmupEnabled,
    bool? adaptiveChunkSizingEnabled,
    bool? transportPacingEnabled,
    bool? nsdEndpointScoringEnabled,
    bool? deviceIdentityKeysEnabled,
    bool? authenticatedLanHandshakeEnabled,
    bool? strictRemoteE2eeEnabled,
    bool? anomalyDetectionEnabled,
    bool? advancedHistoryEnabled,
    bool? scheduledSendV2Enabled,
    bool? friendInsightsEnabled,
  }) {
    return _persist(
      snapshot.copyWith(
        routeWarmupEnabled: routeWarmupEnabled,
        adaptiveChunkSizingEnabled: adaptiveChunkSizingEnabled,
        transportPacingEnabled: transportPacingEnabled,
        nsdEndpointScoringEnabled: nsdEndpointScoringEnabled,
        deviceIdentityKeysEnabled: deviceIdentityKeysEnabled,
        authenticatedLanHandshakeEnabled: authenticatedLanHandshakeEnabled,
        strictRemoteE2eeEnabled: strictRemoteE2eeEnabled,
        anomalyDetectionEnabled: anomalyDetectionEnabled,
        advancedHistoryEnabled: advancedHistoryEnabled,
        scheduledSendV2Enabled: scheduledSendV2Enabled,
        friendInsightsEnabled: friendInsightsEnabled,
      ),
    );
  }

  Future<void> setRouteWarmupEnabled(bool value) =>
      update(routeWarmupEnabled: value);
  Future<void> setAdaptiveChunkSizingEnabled(bool value) =>
      update(adaptiveChunkSizingEnabled: value);
  Future<void> setTransportPacingEnabled(bool value) =>
      update(transportPacingEnabled: value);
  Future<void> setNsdEndpointScoringEnabled(bool value) =>
      update(nsdEndpointScoringEnabled: value);
  Future<void> setDeviceIdentityKeysEnabled(bool value) =>
      update(deviceIdentityKeysEnabled: value);
  Future<void> setAuthenticatedLanHandshakeEnabled(bool value) =>
      update(authenticatedLanHandshakeEnabled: value);
  Future<void> setStrictRemoteE2eeEnabled(bool value) =>
      update(strictRemoteE2eeEnabled: value);
  Future<void> setAnomalyDetectionEnabled(bool value) =>
      update(anomalyDetectionEnabled: value);
  Future<void> setAdvancedHistoryEnabled(bool value) =>
      update(advancedHistoryEnabled: value);
  Future<void> setScheduledSendV2Enabled(bool value) =>
      update(scheduledSendV2Enabled: value);
  Future<void> setFriendInsightsEnabled(bool value) =>
      update(friendInsightsEnabled: value);

  TransferFeatureFlagsSnapshot _readSnapshot() {
    final raw = _storage.read<Map<dynamic, dynamic>>(_storageKey);
    return TransferFeatureFlagsSnapshot.fromJson(raw);
  }

  Future<void> _persist(TransferFeatureFlagsSnapshot next) async {
    _snapshot.value = next;
    await _storage.write(_storageKey, next.toJson());
  }
}
