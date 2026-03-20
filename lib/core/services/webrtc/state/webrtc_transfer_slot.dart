part of '../webrtc_manager.dart';

extension WebRTCTransferSlot on WebRTCManager {
  bool _recoverStaleTransferSlot(String requestedContext) {
    if (_activeTransferSlot == null) return false;

    final peerState = _peerConnection?.connectionState;
    final iceState = _peerConnection?.iceConnectionState;
    final dataState = _dataChannel?.state;

    final peerInactive = _peerConnection == null ||
        peerState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
        iceState == RTCIceConnectionState.RTCIceConnectionStateFailed ||
        iceState == RTCIceConnectionState.RTCIceConnectionStateClosed;
    final dataInactive = _dataChannel == null ||
        dataState == RTCDataChannelState.RTCDataChannelClosed;
    if (!peerInactive || !dataInactive) return false;

    final previousContext = _activeTransferSlot;
    _resetConnectionArtifacts(
      reason: 'recover_stale_slot',
      preserveTransferSlot: false,
    );
    _logTransferState('transfer_slot_recovered_stale', data: {
      'requestedContext': requestedContext,
      'previousContext': previousContext,
      'peerState': peerState?.toString(),
      'iceState': iceState?.toString(),
      'dataState': dataState?.toString(),
    });
    return true;
  }

  bool tryAcquireTransferSlot(String context) {
    if (_activeTransferSlot != null) {
      _recoverStaleTransferSlot(context);
    }
    if (_activeTransferSlot != null) {
      _logTransferState('transfer_slot_busy', data: {
        'requestedContext': context,
        'activeContext': _activeTransferSlot,
      });
      return false;
    }
    _activeTransferSlot = context;
    _logTransferState('transfer_slot_acquired', data: {
      'context': context,
    });
    return true;
  }

  void releaseTransferSlot({String? reason}) {
    if (_activeTransferSlot == null) return;
    final previous = _activeTransferSlot;
    final peerState = _peerConnection?.connectionState;
    final iceState = _peerConnection?.iceConnectionState;
    final dataState = _dataChannel?.state;
    final hasLingeringArtifacts = _peerConnection != null ||
        _dataChannel != null ||
        _activeTransferSessionId != null;
    if (hasLingeringArtifacts) {
      _resetConnectionArtifacts(
        reason: reason == null
            ? 'release_transfer_slot'
            : 'release_transfer_slot_$reason',
        preserveTransferSlot: false,
      );
    } else {
      _activeTransferSlot = null;
      _activeTransferSessionId = null;
      _remoteDeviceId = null;
      _remoteUserId = null;
      _remoteDisplayName = null;
      _incomingTransferId = null;
      _bufferedIncomingRequest = null;
      _queuedCandidates.clear();
      _preSessionCandidates.clear();
      _pendingOfferTransferIds.clear();
    }

    _logTransferState('transfer_slot_released', data: {
      'previousContext': previous,
      if (reason != null) 'reason': reason,
      'peerState': peerState?.toString(),
      'iceState': iceState?.toString(),
      'dataState': dataState?.toString(),
    });
  }

  bool hasConflictingSession(String transferId) {
    return _activeTransferSessionId != null &&
        _activeTransferSessionId != transferId &&
        (_peerConnection != null || _dataChannel != null);
  }
}
