class TransferFeatureFlagKeys {
  static const String routeWarmup = 'routeWarmupEnabled';
  static const String adaptiveChunkSizing = 'adaptiveChunkSizingEnabled';
  static const String transportPacing = 'transportPacingEnabled';
  static const String nsdEndpointScoring = 'nsdEndpointScoringEnabled';
  static const String deviceIdentityKeys = 'deviceIdentityKeysEnabled';
  static const String authenticatedLanHandshake =
      'authenticatedLanHandshakeEnabled';
  static const String strictRemoteE2ee = 'strictRemoteE2eeEnabled';
  static const String anomalyDetection = 'anomalyDetectionEnabled';
  static const String advancedHistory = 'advancedHistoryEnabled';
  static const String scheduledSendV2 = 'scheduledSendV2Enabled';
  static const String friendInsights = 'friendInsightsEnabled';
}

class TransferFeatureFlagsSnapshot {
  const TransferFeatureFlagsSnapshot({
    this.routeWarmupEnabled = false,
    this.adaptiveChunkSizingEnabled = false,
    this.transportPacingEnabled = false,
    this.nsdEndpointScoringEnabled = false,
    this.deviceIdentityKeysEnabled = false,
    this.authenticatedLanHandshakeEnabled = false,
    this.strictRemoteE2eeEnabled = false,
    this.anomalyDetectionEnabled = false,
    this.advancedHistoryEnabled = false,
    this.scheduledSendV2Enabled = false,
    this.friendInsightsEnabled = false,
  });

  final bool routeWarmupEnabled;
  final bool adaptiveChunkSizingEnabled;
  final bool transportPacingEnabled;
  final bool nsdEndpointScoringEnabled;
  final bool deviceIdentityKeysEnabled;
  final bool authenticatedLanHandshakeEnabled;
  final bool strictRemoteE2eeEnabled;
  final bool anomalyDetectionEnabled;
  final bool advancedHistoryEnabled;
  final bool scheduledSendV2Enabled;
  final bool friendInsightsEnabled;

  factory TransferFeatureFlagsSnapshot.defaults() {
    return const TransferFeatureFlagsSnapshot();
  }

  factory TransferFeatureFlagsSnapshot.fromJson(Map<dynamic, dynamic>? raw) {
    final data = raw ?? const <dynamic, dynamic>{};
    final defaults = TransferFeatureFlagsSnapshot.defaults();
    return TransferFeatureFlagsSnapshot(
      routeWarmupEnabled: data[TransferFeatureFlagKeys.routeWarmup] as bool? ??
          defaults.routeWarmupEnabled,
      adaptiveChunkSizingEnabled:
          data[TransferFeatureFlagKeys.adaptiveChunkSizing] as bool? ??
              defaults.adaptiveChunkSizingEnabled,
      transportPacingEnabled:
          data[TransferFeatureFlagKeys.transportPacing] as bool? ??
              defaults.transportPacingEnabled,
      nsdEndpointScoringEnabled:
          data[TransferFeatureFlagKeys.nsdEndpointScoring] as bool? ??
              defaults.nsdEndpointScoringEnabled,
      deviceIdentityKeysEnabled:
          data[TransferFeatureFlagKeys.deviceIdentityKeys] as bool? ??
              defaults.deviceIdentityKeysEnabled,
      authenticatedLanHandshakeEnabled:
          data[TransferFeatureFlagKeys.authenticatedLanHandshake] as bool? ??
              defaults.authenticatedLanHandshakeEnabled,
      strictRemoteE2eeEnabled:
          data[TransferFeatureFlagKeys.strictRemoteE2ee] as bool? ??
              defaults.strictRemoteE2eeEnabled,
      anomalyDetectionEnabled:
          data[TransferFeatureFlagKeys.anomalyDetection] as bool? ??
              defaults.anomalyDetectionEnabled,
      advancedHistoryEnabled:
          data[TransferFeatureFlagKeys.advancedHistory] as bool? ??
              defaults.advancedHistoryEnabled,
      scheduledSendV2Enabled:
          data[TransferFeatureFlagKeys.scheduledSendV2] as bool? ??
              defaults.scheduledSendV2Enabled,
      friendInsightsEnabled:
          data[TransferFeatureFlagKeys.friendInsights] as bool? ??
              defaults.friendInsightsEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        TransferFeatureFlagKeys.adaptiveChunkSizing: adaptiveChunkSizingEnabled,
        TransferFeatureFlagKeys.transportPacing: transportPacingEnabled,
        TransferFeatureFlagKeys.routeWarmup: routeWarmupEnabled,
        TransferFeatureFlagKeys.nsdEndpointScoring: nsdEndpointScoringEnabled,
        TransferFeatureFlagKeys.deviceIdentityKeys: deviceIdentityKeysEnabled,
        TransferFeatureFlagKeys.authenticatedLanHandshake:
            authenticatedLanHandshakeEnabled,
        TransferFeatureFlagKeys.strictRemoteE2ee: strictRemoteE2eeEnabled,
        TransferFeatureFlagKeys.anomalyDetection: anomalyDetectionEnabled,
        TransferFeatureFlagKeys.advancedHistory: advancedHistoryEnabled,
        TransferFeatureFlagKeys.scheduledSendV2: scheduledSendV2Enabled,
        TransferFeatureFlagKeys.friendInsights: friendInsightsEnabled,
      };

  TransferFeatureFlagsSnapshot copyWith({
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
      advancedHistoryEnabled:
          advancedHistoryEnabled ?? this.advancedHistoryEnabled,
      scheduledSendV2Enabled:
          scheduledSendV2Enabled ?? this.scheduledSendV2Enabled,
      friendInsightsEnabled:
          friendInsightsEnabled ?? this.friendInsightsEnabled,
    );
  }

  List<String> get enabledKeys => [
        if (routeWarmupEnabled) TransferFeatureFlagKeys.routeWarmup,
        if (adaptiveChunkSizingEnabled)
          TransferFeatureFlagKeys.adaptiveChunkSizing,
        if (transportPacingEnabled) TransferFeatureFlagKeys.transportPacing,
        if (nsdEndpointScoringEnabled)
          TransferFeatureFlagKeys.nsdEndpointScoring,
        if (deviceIdentityKeysEnabled)
          TransferFeatureFlagKeys.deviceIdentityKeys,
        if (authenticatedLanHandshakeEnabled)
          TransferFeatureFlagKeys.authenticatedLanHandshake,
        if (strictRemoteE2eeEnabled) TransferFeatureFlagKeys.strictRemoteE2ee,
        if (anomalyDetectionEnabled) TransferFeatureFlagKeys.anomalyDetection,
        if (advancedHistoryEnabled) TransferFeatureFlagKeys.advancedHistory,
        if (scheduledSendV2Enabled) TransferFeatureFlagKeys.scheduledSendV2,
        if (friendInsightsEnabled) TransferFeatureFlagKeys.friendInsights,
      ];
}
