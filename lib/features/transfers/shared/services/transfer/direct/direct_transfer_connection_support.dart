import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';

class DirectTransferAttemptPlan {
  final bool forceRelay;
  final bool allowPrivateHostCandidates;
  final WebRTCConnectionProfile connectionProfile;
  final String status;

  const DirectTransferAttemptPlan({
    required this.forceRelay,
    required this.allowPrivateHostCandidates,
    required this.connectionProfile,
    required this.status,
  });
}

class WarmDirectTransferConnection {
  final DirectTransferTarget target;
  final DirectTransferConnection connection;
  final DateTime expiresAt;

  const WarmDirectTransferConnection({
    required this.target,
    required this.connection,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class DirectTransferRoutePlanCacheEntry {
  final String cacheKey;
  final DirectTransferTarget target;
  final String? networkHintHash;
  final TransferTransportOverride overrideMode;
  final DirectTransferRoutePlan routePlan;
  final DateTime cachedAt;
  final DateTime expiresAt;

  const DirectTransferRoutePlanCacheEntry({
    required this.cacheKey,
    required this.target,
    required this.networkHintHash,
    required this.overrideMode,
    required this.routePlan,
    required this.cachedAt,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  int get ageMilliseconds => DateTime.now().difference(cachedAt).inMilliseconds;
}

String directTransferRoutePlanCacheKey({
  required DirectTransferTarget target,
  required String? networkHintHash,
  required TransferTransportOverride overrideMode,
}) {
  return [
    target.recipientUid,
    target.recipientDeviceId,
    target.preference.name,
    target.sameLocalNetworkHint?.toString() ?? 'null',
    networkHintHash ?? 'no-network-hint',
    overrideMode.name,
  ].join('|');
}

DirectTransferRoutePlanCacheEntry buildDirectTransferRoutePlanCacheEntry({
  required DirectTransferTarget target,
  required String? networkHintHash,
  required TransferTransportOverride overrideMode,
  required DirectTransferRoutePlan routePlan,
  Duration ttl = const Duration(minutes: 10),
}) {
  final now = DateTime.now();
  final cacheKey = directTransferRoutePlanCacheKey(
    target: target,
    networkHintHash: networkHintHash,
    overrideMode: overrideMode,
  );
  return DirectTransferRoutePlanCacheEntry(
    cacheKey: cacheKey,
    target: target,
    networkHintHash: networkHintHash,
    overrideMode: overrideMode,
    routePlan: routePlan,
    cachedAt: now,
    expiresAt: now.add(ttl),
  );
}

List<DirectTransferAttemptPlan> buildDirectTransferAttempts({
  required DirectTransferRoutePlan routePlan,
  required TransferTransportOverride overrideMode,
}) {
  DirectTransferAttemptPlan directAttempt() => DirectTransferAttemptPlan(
        forceRelay: false,
        allowPrivateHostCandidates: routePlan.sameLocalNetwork,
        connectionProfile: routePlan.sameLocalNetwork
            ? WebRTCConnectionProfile.lanOptimized
            : WebRTCConnectionProfile.balanced,
        status: routePlan.sameLocalNetwork
            ? 'Connecting on local network...'
            : 'Connecting...',
      );
  const relayAttempt = DirectTransferAttemptPlan(
    forceRelay: true,
    allowPrivateHostCandidates: false,
    connectionProfile: WebRTCConnectionProfile.relayOptimized,
    status: 'Connecting (relay)...',
  );

  if (overrideMode == TransferTransportOverride.forceDirect) {
    return [directAttempt()];
  }
  if (overrideMode == TransferTransportOverride.forceRelay) {
    return const [relayAttempt];
  }
  if (routePlan.effectivePreference == WebRTCTransportPreference.preferRelay) {
    return [relayAttempt, directAttempt()];
  }
  return [directAttempt(), relayAttempt];
}
