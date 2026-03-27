import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';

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

  const DirectTransferTarget({
    required this.recipientUid,
    required this.recipientDeviceId,
    required this.displayName,
    this.preference = DirectTransferPreference.auto,
    this.sameLocalNetworkHint,
  });
}

class DirectTransferConnection {
  final String sessionId;
  final bool sameLocalNetwork;
  final bool allowPrivateHostCandidates;
  final WebRTCTransportPreference effectivePreference;
  final WebRTCConnectionProfile connectionProfile;
  final TransferSessionCreateResult sessionResult;

  const DirectTransferConnection({
    required this.sessionId,
    required this.sameLocalNetwork,
    required this.allowPrivateHostCandidates,
    required this.effectivePreference,
    required this.connectionProfile,
    required this.sessionResult,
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

typedef DirectTransferStatusCallback = void Function(
  String status, {
  String? detail,
});

typedef DirectTransferEventCallback = void Function(
  String event, {
  Map<String, dynamic>? data,
});
