part of '../webrtc_manager.dart';

extension WebRTCTransferSessionState on WebRTCManager {
  void _markPendingOfferTransfer(String transferId) {
    _pendingOfferTransferIds.add(transferId);
    _logTransferState('offer_pending_validation', transferId: transferId);
  }

  void _clearPendingOfferTransfer(String transferId, {String? reason}) {
    _pendingOfferTransferIds.remove(transferId);
    final removed = _preSessionCandidates.remove(transferId);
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
    final buffered = _preSessionCandidates.putIfAbsent(
        transferId, () => <RTCIceCandidate>[]);
    buffered.add(candidate);
    _logTransferState(stage, transferId: transferId, data: {
      'candidateType': _candidateType(candidate),
      'bufferedCount': buffered.length,
      'activeSessionId': _activeTransferSessionId,
    });
  }

  void _activateTransferSession(String transferId) {
    _activeTransferSessionId = transferId;
    _pendingOfferTransferIds.remove(transferId);

    final promoted = _preSessionCandidates.remove(transferId);
    if (promoted != null && promoted.isNotEmpty) {
      _queuedCandidates.addAll(promoted);
      _logTransferState('pre_session_candidates_promoted',
          transferId: transferId,
          data: {
            'promotedCount': promoted.length,
            'queuedCount': _queuedCandidates.length,
          });
    }

    final staleTransferIds = _preSessionCandidates.keys
        .where((candidateTransferId) => candidateTransferId != transferId)
        .toList(growable: false);
    for (final staleTransferId in staleTransferIds) {
      _clearPendingOfferTransfer(staleTransferId,
          reason: 'replaced_by_$transferId');
    }
    _pendingOfferTransferIds
        .removeWhere((pendingId) => pendingId != transferId);
  }
}
