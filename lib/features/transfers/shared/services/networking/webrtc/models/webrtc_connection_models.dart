/// Strongly typed data model for WebRTC phase telemetry.
class WebRTCTelemetryData {
  final String phase;
  final int? elapsedMs;
  final int? timeoutSeconds;
  final String? blockingSessionId;
  final bool? contended;
  final bool? cacheHit;
  final int? cacheAgeMs;
  final String? turnServerGroup;
  final String? turnRegion;
  final int? turnUrlCount;
  final int? iceCandidatePoolSize;
  final String? iceTransportPolicy;
  final bool? forceRelay;
  final bool? allowPrivateHostCandidates;
  final String? connectionProfile;
  final String? peerState;
  final String? iceState;
  final String? dataChannelState;

  const WebRTCTelemetryData({
    required this.phase,
    this.elapsedMs,
    this.timeoutSeconds,
    this.blockingSessionId,
    this.contended,
    this.cacheHit,
    this.cacheAgeMs,
    this.turnServerGroup,
    this.turnRegion,
    this.turnUrlCount,
    this.iceCandidatePoolSize,
    this.iceTransportPolicy,
    this.forceRelay,
    this.allowPrivateHostCandidates,
    this.connectionProfile,
    this.peerState,
    this.iceState,
    this.dataChannelState,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'phase': phase,
      if (elapsedMs != null) 'elapsedMs': elapsedMs,
      if (timeoutSeconds != null) 'timeoutSeconds': timeoutSeconds,
      if (blockingSessionId != null) 'blockingSessionId': blockingSessionId,
      if (contended != null) 'contended': contended,
      if (cacheHit != null) 'cacheHit': cacheHit,
      if (cacheAgeMs != null) 'cacheAgeMs': cacheAgeMs,
      if (turnServerGroup != null) 'turnServerGroup': turnServerGroup,
      if (turnRegion != null) 'turnRegion': turnRegion,
      if (turnUrlCount != null) 'turnUrlCount': turnUrlCount,
      if (iceCandidatePoolSize != null) 'iceCandidatePoolSize': iceCandidatePoolSize,
      if (iceTransportPolicy != null) 'iceTransportPolicy': iceTransportPolicy,
      if (forceRelay != null) 'forceRelay': forceRelay,
      if (allowPrivateHostCandidates != null)
        'allowPrivateHostCandidates': allowPrivateHostCandidates,
      if (connectionProfile != null) 'connectionProfile': connectionProfile,
      if (peerState != null) 'peerState': peerState,
      if (iceState != null) 'iceState': iceState,
      if (dataChannelState != null) 'dataChannelState': dataChannelState,
    };
  }
}

/// Strongly typed WebRTC connection config override parameters.
class WebRTCConfigOverride {
  final List<Map<String, dynamic>>? iceServers;
  final String? iceTransportPolicy;
  final int? iceCandidatePoolSize;

  const WebRTCConfigOverride({
    this.iceServers,
    this.iceTransportPolicy,
    this.iceCandidatePoolSize,
  });

  factory WebRTCConfigOverride.fromMap(Map<String, dynamic> map) {
    return WebRTCConfigOverride(
      iceServers: (map['iceServers'] as List?)
          ?.map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      iceTransportPolicy: map['iceTransportPolicy']?.toString(),
      iceCandidatePoolSize: (map['iceCandidatePoolSize'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (iceServers != null) 'iceServers': iceServers,
      if (iceTransportPolicy != null) 'iceTransportPolicy': iceTransportPolicy,
      if (iceCandidatePoolSize != null)
        'iceCandidatePoolSize': iceCandidatePoolSize,
    };
  }
}
