import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_connection_support.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';

Future<DirectTransferRoutePlan> resolveDirectTransferRoutePlan({
  required DirectTransferTarget target,
  required AuthService authService,
  required DeviceService deviceService,
  required TransferTransportOverride overrideMode,
}) async {
  final sameLocalNetwork = await _resolveSameLocalNetwork(
    target: target,
    authService: authService,
    deviceService: deviceService,
  );
  return resolveDirectTransferRoutePlanFor(
    preference: target.preference,
    sameLocalNetwork: sameLocalNetwork,
    overrideMode: overrideMode,
  );
}

Future<bool> _resolveSameLocalNetwork({
  required DirectTransferTarget target,
  required AuthService authService,
  required DeviceService deviceService,
}) async {
  if (target.sameLocalNetworkHint != null) {
    return target.sameLocalNetworkHint!;
  }
  try {
    final targetDevice = await deviceService.fetchDeviceForUser(
      target.recipientUid,
      target.recipientDeviceId,
    );
    if (targetDevice != null) {
      return deviceService.isLikelySameLocalNetwork(targetDevice);
    }
  } catch (_) {}
  return false;
}

DirectTransferRoutePlan resolveDirectTransferRoutePlanFor({
  required DirectTransferPreference preference,
  required bool sameLocalNetwork,
  required TransferTransportOverride overrideMode,
}) {
  if (overrideMode == TransferTransportOverride.forceDirect) {
    return DirectTransferRoutePlan(
      sameLocalNetwork: sameLocalNetwork,
      allowPrivateHostCandidates: true,
      effectivePreference: WebRTCTransportPreference.preferDirect,
      connectionProfile: sameLocalNetwork
          ? WebRTCConnectionProfile.lanOptimized
          : WebRTCConnectionProfile.balanced,
    );
  }
  if (overrideMode == TransferTransportOverride.forceRelay) {
    return const DirectTransferRoutePlan(
      sameLocalNetwork: false,
      allowPrivateHostCandidates: false,
      effectivePreference: WebRTCTransportPreference.preferRelay,
      connectionProfile: WebRTCConnectionProfile.relayOptimized,
    );
  }
  if (preference == DirectTransferPreference.preferRelay) {
    return DirectTransferRoutePlan(
      sameLocalNetwork: sameLocalNetwork,
      allowPrivateHostCandidates: false,
      effectivePreference: WebRTCTransportPreference.preferRelay,
      connectionProfile: WebRTCConnectionProfile.relayOptimized,
    );
  }
  if (preference == DirectTransferPreference.preferDirect) {
    return DirectTransferRoutePlan(
      sameLocalNetwork: sameLocalNetwork,
      allowPrivateHostCandidates: true,
      effectivePreference: WebRTCTransportPreference.preferDirect,
      connectionProfile: sameLocalNetwork
          ? WebRTCConnectionProfile.lanOptimized
          : WebRTCConnectionProfile.balanced,
    );
  }
  return DirectTransferRoutePlan(
    sameLocalNetwork: sameLocalNetwork,
    allowPrivateHostCandidates: true,
    effectivePreference: sameLocalNetwork
        ? WebRTCTransportPreference.preferDirect
        : WebRTCTransportPreference.preferDirect,
    connectionProfile: sameLocalNetwork
        ? WebRTCConnectionProfile.lanOptimized
        : WebRTCConnectionProfile.balanced,
  );
}

List<DirectTransferAttemptPlan> buildDirectTransferAttemptsForPlan({
  required DirectTransferRoutePlan routePlan,
  required TransferTransportOverride overrideMode,
  DirectTransferRouteCacheEntry? cachedEntry,
}) {
  final attempts = buildDirectTransferAttempts(
    routePlan: routePlan,
    overrideMode: overrideMode,
  );
  if (overrideMode != TransferTransportOverride.auto ||
      cachedEntry == null ||
      cachedEntry.forceRelay) {
    return attempts;
  }

  final cachedAttempt = DirectTransferAttemptPlan(
    forceRelay: cachedEntry.forceRelay,
    allowPrivateHostCandidates: cachedEntry.allowPrivateHostCandidates,
    connectionProfile: cachedEntry.connectionProfile,
    status: cachedEntry.forceRelay
        ? 'Connecting (relay)…'
        : (cachedEntry.sameLocalNetwork
            ? 'Connecting on local network…'
            : 'Connecting…'),
  );

  final reordered = <DirectTransferAttemptPlan>[cachedAttempt];
  for (final attempt in attempts) {
    final isDuplicate = attempt.forceRelay == cachedAttempt.forceRelay &&
        attempt.allowPrivateHostCandidates ==
            cachedAttempt.allowPrivateHostCandidates &&
        attempt.connectionProfile == cachedAttempt.connectionProfile;
    if (!isDuplicate) {
      reordered.add(attempt);
    }
  }
  return reordered;
}
