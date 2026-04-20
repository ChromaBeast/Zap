import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class TransferFeatureFlagsSnapshot {
  const TransferFeatureFlagsSnapshot({
    required this.routeWarmupEnabled,
    required this.adaptiveChunkSizingEnabled,
    required this.transportPacingEnabled,
    required this.nsdEndpointScoringEnabled,
    required this.deviceIdentityKeysEnabled,
    required this.authenticatedLanHandshakeEnabled,
    required this.strictRemoteE2eeEnabled,
    required this.anomalyDetectionEnabled,
  });

  final bool routeWarmupEnabled;
  final bool adaptiveChunkSizingEnabled;
  final bool transportPacingEnabled;
  final bool nsdEndpointScoringEnabled;
  final bool deviceIdentityKeysEnabled;
  final bool authenticatedLanHandshakeEnabled;
  final bool strictRemoteE2eeEnabled;
  final bool anomalyDetectionEnabled;

  factory TransferFeatureFlagsSnapshot.defaults() {
    return const TransferFeatureFlagsSnapshot(
      routeWarmupEnabled: false,
      adaptiveChunkSizingEnabled: false,
      transportPacingEnabled: false,
      nsdEndpointScoringEnabled: false,
      deviceIdentityKeysEnabled: false,
      authenticatedLanHandshakeEnabled: false,
      strictRemoteE2eeEnabled: false,
      anomalyDetectionEnabled: false,
    );
  }

  factory TransferFeatureFlagsSnapshot.fromJson(Map<dynamic, dynamic>? raw) {
    final data = raw == null ? const <dynamic, dynamic>{} : raw;
    final defaults = TransferFeatureFlagsSnapshot.defaults();
    return TransferFeatureFlagsSnapshot(
      routeWarmupEnabled:
          data['routeWarmupEnabled'] as bool? ?? defaults.routeWarmupEnabled,
      adaptiveChunkSizingEnabled: data['adaptiveChunkSizingEnabled'] as bool? ??
          defaults.adaptiveChunkSizingEnabled,
      transportPacingEnabled: data['transportPacingEnabled'] as bool? ??
          defaults.transportPacingEnabled,
      nsdEndpointScoringEnabled: data['nsdEndpointScoringEnabled'] as bool? ??
          defaults.nsdEndpointScoringEnabled,
      deviceIdentityKeysEnabled: data['deviceIdentityKeysEnabled'] as bool? ??
          defaults.deviceIdentityKeysEnabled,
      authenticatedLanHandshakeEnabled:
          data['authenticatedLanHandshakeEnabled'] as bool? ??
              defaults.authenticatedLanHandshakeEnabled,
      strictRemoteE2eeEnabled: data['strictRemoteE2eeEnabled'] as bool? ??
          defaults.strictRemoteE2eeEnabled,
      anomalyDetectionEnabled: data['anomalyDetectionEnabled'] as bool? ??
          defaults.anomalyDetectionEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'routeWarmupEnabled': routeWarmupEnabled,
      'adaptiveChunkSizingEnabled': adaptiveChunkSizingEnabled,
      'transportPacingEnabled': transportPacingEnabled,
      'nsdEndpointScoringEnabled': nsdEndpointScoringEnabled,
      'deviceIdentityKeysEnabled': deviceIdentityKeysEnabled,
      'authenticatedLanHandshakeEnabled': authenticatedLanHandshakeEnabled,
      'strictRemoteE2eeEnabled': strictRemoteE2eeEnabled,
      'anomalyDetectionEnabled': anomalyDetectionEnabled,
    };
  }

  TransferFeatureFlagsSnapshot copyWith({
    bool? routeWarmupEnabled,
    bool? adaptiveChunkSizingEnabled,
    bool? transportPacingEnabled,
    bool? nsdEndpointScoringEnabled,
    bool? deviceIdentityKeysEnabled,
    bool? authenticatedLanHandshakeEnabled,
    bool? strictRemoteE2eeEnabled,
    bool? anomalyDetectionEnabled,
  }) {
    return TransferFeatureFlagsSnapshot(
      routeWarmupEnabled: routeWarmupEnabled ?? this.routeWarmupEnabled,
      adaptiveChunkSizingEnabled:
          adaptiveChunkSizingEnabled ?? this.adaptiveChunkSizingEnabled,
      transportPacingEnabled:
          transportPacingEnabled ?? this.transportPacingEnabled,
      nsdEndpointScoringEnabled:
          nsdEndpointScoringEnabled ?? this.nsdEndpointScoringEnabled,
      deviceIdentityKeysEnabled:
          deviceIdentityKeysEnabled ?? this.deviceIdentityKeysEnabled,
      authenticatedLanHandshakeEnabled: authenticatedLanHandshakeEnabled ??
          this.authenticatedLanHandshakeEnabled,
      strictRemoteE2eeEnabled:
          strictRemoteE2eeEnabled ?? this.strictRemoteE2eeEnabled,
      anomalyDetectionEnabled:
          anomalyDetectionEnabled ?? this.anomalyDetectionEnabled,
    );
  }

  List<String> get enabledKeys {
    return [
      if (routeWarmupEnabled) TransferFeatureFlagsService.routeWarmupKey,
      if (adaptiveChunkSizingEnabled)
        TransferFeatureFlagsService.adaptiveChunkSizingKey,
      if (transportPacingEnabled)
        TransferFeatureFlagsService.transportPacingKey,
      if (nsdEndpointScoringEnabled)
        TransferFeatureFlagsService.nsdEndpointScoringKey,
      if (deviceIdentityKeysEnabled)
        TransferFeatureFlagsService.deviceIdentityKeysKey,
      if (authenticatedLanHandshakeEnabled)
        TransferFeatureFlagsService.authenticatedLanHandshakeKey,
      if (strictRemoteE2eeEnabled)
        TransferFeatureFlagsService.strictRemoteE2eeKey,
      if (anomalyDetectionEnabled)
        TransferFeatureFlagsService.anomalyDetectionKey,
    ];
  }
}

class TransferFeatureFlagsService extends GetxService {
  TransferFeatureFlagsService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _storageKey = 'transfer.featureFlags';

  static const String routeWarmupKey = 'routeWarmupEnabled';
  static const String adaptiveChunkSizingKey = 'adaptiveChunkSizingEnabled';
  static const String transportPacingKey = 'transportPacingEnabled';
  static const String nsdEndpointScoringKey = 'nsdEndpointScoringEnabled';
  static const String deviceIdentityKeysKey = 'deviceIdentityKeysEnabled';
  static const String authenticatedLanHandshakeKey =
      'authenticatedLanHandshakeEnabled';
  static const String strictRemoteE2eeKey = 'strictRemoteE2eeEnabled';
  static const String anomalyDetectionKey = 'anomalyDetectionEnabled';

  final GetStorage _storage;
  final Rx<TransferFeatureFlagsSnapshot> _snapshot =
      TransferFeatureFlagsSnapshot.defaults().obs;

  TransferFeatureFlagsSnapshot get snapshot => _snapshot.value;

  bool get routeWarmupEnabled => snapshot.routeWarmupEnabled;
  bool get adaptiveChunkSizingEnabled => snapshot.adaptiveChunkSizingEnabled;
  bool get transportPacingEnabled => snapshot.transportPacingEnabled;
  bool get nsdEndpointScoringEnabled => snapshot.nsdEndpointScoringEnabled;
  bool get deviceIdentityKeysEnabled => snapshot.deviceIdentityKeysEnabled;
  bool get authenticatedLanHandshakeEnabled =>
      snapshot.authenticatedLanHandshakeEnabled;
  bool get strictRemoteE2eeEnabled => snapshot.strictRemoteE2eeEnabled;
  bool get anomalyDetectionEnabled => snapshot.anomalyDetectionEnabled;

  List<String> get enabledKeys => snapshot.enabledKeys;

  @override
  void onInit() {
    super.onInit();
    _snapshot.value = _readSnapshot();
  }

  Map<String, dynamic> diagnosticsJson() {
    return {
      ...snapshot.toJson(),
      'enabledKeys': enabledKeys,
    };
  }

  bool isEnabled(String key) {
    switch (key) {
      case routeWarmupKey:
        return routeWarmupEnabled;
      case adaptiveChunkSizingKey:
        return adaptiveChunkSizingEnabled;
      case transportPacingKey:
        return transportPacingEnabled;
      case nsdEndpointScoringKey:
        return nsdEndpointScoringEnabled;
      case deviceIdentityKeysKey:
        return deviceIdentityKeysEnabled;
      case authenticatedLanHandshakeKey:
        return authenticatedLanHandshakeEnabled;
      case strictRemoteE2eeKey:
        return strictRemoteE2eeEnabled;
      case anomalyDetectionKey:
        return anomalyDetectionEnabled;
      default:
        return false;
    }
  }

  Future<void> resetToDefaults() async {
    await _persist(TransferFeatureFlagsSnapshot.defaults());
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

  TransferFeatureFlagsSnapshot _readSnapshot() {
    final raw = _storage.read<Map<dynamic, dynamic>>(_storageKey);
    return TransferFeatureFlagsSnapshot.fromJson(raw);
  }

  Future<void> _persist(TransferFeatureFlagsSnapshot next) async {
    _snapshot.value = next;
    await _storage.write(_storageKey, next.toJson());
  }
}
