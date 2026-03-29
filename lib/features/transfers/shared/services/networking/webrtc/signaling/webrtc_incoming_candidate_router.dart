import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

enum WebRTCIncomingCandidateDisposition {
  bufferPendingOffer,
  queueActiveSession,
  queuePreValidation,
  applyNow,
  ignoreMismatch,
}

class WebRTCIncomingCandidateState {
  const WebRTCIncomingCandidateState({
    required this.transferId,
    required this.isActiveSession,
    required this.hasPendingOfferTransfer,
    required this.sessionHasPeerConnection,
    required this.isInitiator,
    required this.hasActiveTransferAdmission,
  });

  final String transferId;
  final bool isActiveSession;
  final bool hasPendingOfferTransfer;
  final bool sessionHasPeerConnection;
  final bool isInitiator;
  final bool hasActiveTransferAdmission;
}

class WebRTCIncomingCandidateRouter {
  const WebRTCIncomingCandidateRouter._();

  @visibleForTesting
  static List<RTCIceCandidate> snapshotQueuedCandidates(
    Iterable<RTCIceCandidate> candidates,
  ) {
    return List<RTCIceCandidate>.of(candidates);
  }

  @visibleForTesting
  static void restoreQueuedCandidates(
    List<RTCIceCandidate> target,
    Iterable<RTCIceCandidate> snapshot,
  ) {
    target.addAll(snapshot);
  }

  @visibleForTesting
  static WebRTCIncomingCandidateDisposition decide(
    WebRTCIncomingCandidateState state,
  ) {
    if (state.hasPendingOfferTransfer) {
      return WebRTCIncomingCandidateDisposition.bufferPendingOffer;
    }

    if (state.isActiveSession) {
      return state.sessionHasPeerConnection
          ? WebRTCIncomingCandidateDisposition.applyNow
          : WebRTCIncomingCandidateDisposition.queueActiveSession;
    }

    if (!state.isInitiator &&
        state.hasActiveTransferAdmission &&
        !state.sessionHasPeerConnection) {
      return WebRTCIncomingCandidateDisposition.queuePreValidation;
    }

    if (state.sessionHasPeerConnection) {
      return WebRTCIncomingCandidateDisposition.applyNow;
    }

    return WebRTCIncomingCandidateDisposition.ignoreMismatch;
  }
}
