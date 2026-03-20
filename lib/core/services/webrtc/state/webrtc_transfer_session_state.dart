part of '../webrtc_manager.dart';

extension WebRTCTransferSessionState on WebRTCManager {
  void _markPendingOfferTransfer(String transferId) {
    final session = _resolveSessionForTransfer(transferId);
    session.pendingOfferTransferIds.add(transferId);
    _logTransferState('offer_pending_validation', transferId: transferId);
  }

  void _clearPendingOfferTransfer(String transferId, {String? reason}) {
    final session = _sessionStore.sessionFor(transferId);
    session?.pendingOfferTransferIds.remove(transferId);
    final removed = session?.preSessionCandidates.remove(transferId);
    if ((removed?.isNotEmpty ?? false) || reason != null) {
      _logTransferState('pre_session_candidates_cleared',
          transferId: transferId,
          data: {
            'clearedCount': removed?.length ?? 0,
            if (reason != null) 'reason': reason,
          });
    }
  }

  void _bufferPreSessionCandidate(String transferId, RTCIceCandidate candidate,
      {required String stage}) {
    final session = _resolveSessionForTransfer(transferId);
    final buffered = session.preSessionCandidates.putIfAbsent(
      transferId,
      () => <RTCIceCandidate>[],
    );
    buffered.add(candidate);
    _logTransferState(stage, transferId: transferId, data: {
      'candidateType': _candidateType(candidate),
      'bufferedCount': buffered.length,
      'activeSessionId': _activeTransferSessionId,
    });
  }

  void _activateTransferSession(String transferId) {
    final session = _resolveSessionForTransfer(transferId, activate: true);
    session.pendingOfferTransferIds.remove(transferId);

    final promoted = session.preSessionCandidates.remove(transferId);
    if (promoted != null && promoted.isNotEmpty) {
      _queuedCandidates.addAll(promoted);
      _logTransferState('pre_session_candidates_promoted',
          transferId: transferId,
          data: {
            'promotedCount': promoted.length,
            'queuedCount': _queuedCandidates.length,
          });
    }

    _dropInactiveSessionsExcept(transferId);
  }
}
