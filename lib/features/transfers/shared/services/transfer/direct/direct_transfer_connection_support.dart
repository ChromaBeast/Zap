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

List<DirectTransferAttemptPlan> buildDirectTransferAttempts({
  required DirectTransferTarget target,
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
  if (target.preference == DirectTransferPreference.preferRelay) {
    return [relayAttempt, directAttempt()];
  }
  return [directAttempt(), relayAttempt];
}
