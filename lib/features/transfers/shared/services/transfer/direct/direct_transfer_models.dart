import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';

enum DirectTransferPreference {
  auto,
  preferDirect,
  preferRelay,
}

class DirectTransferTarget {
  final String recipientUid;
  final String recipientDeviceId;
  final String displayName;
  final DirectTransferPreference preference;
  final bool? sameLocalNetworkHint;
  final String? friendRequestId;

  const DirectTransferTarget({
    required this.recipientUid,
    required this.recipientDeviceId,
    required this.displayName,
    this.preference = DirectTransferPreference.auto,
    this.sameLocalNetworkHint,
    this.friendRequestId,
  });
}

class DirectTransferConnection {
  final String sessionId;
  final bool sameLocalNetwork;
  final bool allowPrivateHostCandidates;
  final WebRTCTransportPreference effectivePreference;
  final WebRTCConnectionProfile connectionProfile;
  final TransferSessionCreateResult sessionResult;
  final String routeKind;
  final String connectionSubtype;
  final bool fallbackUsed;
  final List<String> fallbackChain;
  final int setupLatencyMs;
  final LocalNearbyPeer? lanPeer;
  final String? lanSecret;

  const DirectTransferConnection({
    required this.sessionId,
    required this.sameLocalNetwork,
    required this.allowPrivateHostCandidates,
    required this.effectivePreference,
    required this.connectionProfile,
    required this.sessionResult,
    required this.routeKind,
    required this.connectionSubtype,
    required this.fallbackUsed,
    required this.fallbackChain,
    required this.setupLatencyMs,
    this.lanPeer,
    this.lanSecret,
  });
}

class DirectTransferRoutePlan {
  final bool sameLocalNetwork;
  final bool allowPrivateHostCandidates;
  final WebRTCTransportPreference effectivePreference;
  final WebRTCConnectionProfile connectionProfile;

  const DirectTransferRoutePlan({
    required this.sameLocalNetwork,
    required this.allowPrivateHostCandidates,
    required this.effectivePreference,
    required this.connectionProfile,
  });
}

class DirectTransferRouteCacheEntry {
  final String recipientUid;
  final String recipientDeviceId;
  final String? networkHintHash;
  final bool sameLocalNetwork;
  final bool allowPrivateHostCandidates;
  final WebRTCTransportPreference effectivePreference;
  final WebRTCConnectionProfile connectionProfile;
  final bool forceRelay;
  final DateTime recordedAt;

  const DirectTransferRouteCacheEntry({
    required this.recipientUid,
    required this.recipientDeviceId,
    required this.networkHintHash,
    required this.sameLocalNetwork,
    required this.allowPrivateHostCandidates,
    required this.effectivePreference,
    required this.connectionProfile,
    required this.forceRelay,
    required this.recordedAt,
  });

  DirectTransferRoutePlan get routePlan => DirectTransferRoutePlan(
        sameLocalNetwork: sameLocalNetwork,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
        effectivePreference: effectivePreference,
        connectionProfile: connectionProfile,
      );

  bool isForTarget(DirectTransferTarget target) =>
      recipientUid == target.recipientUid &&
      recipientDeviceId == target.recipientDeviceId;

  bool matchesNetworkHint(String? value) => networkHintHash == value;

  bool isExpired(Duration ttl, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    return reference.isAfter(recordedAt.add(ttl));
  }
}

typedef DirectTransferStatusCallback = void Function(
  String status, {
  String? detail,
});

typedef DirectTransferEventCallback = void Function(
  String event, {
  Map<String, dynamic>? data,
});
