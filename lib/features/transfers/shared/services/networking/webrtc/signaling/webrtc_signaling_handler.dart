part of '../webrtc_manager.dart';

extension WebRTCSignalingHandler on WebRTCManager {
  bool _isValidRemoteSessionDescription(
    RTCSessionDescription description, {
    required String context,
  }) {
    final sdp = description.sdp?.trim() ?? '';
    final sdpType = description.type?.trim() ?? '';
    if (sdp.isEmpty || sdpType.isEmpty) {
      Get.log('WebRTC: Rejecting $context with empty or missing SDP');
      _logTransferState('remote_description_rejected_invalid_sdp', data: {
        'context': context,
        'sdpType': sdpType,
        'hasSdp': sdp.isNotEmpty,
      });
      return false;
    }

    return true;
  }

  Future<void> _handleOffer(
    RTCSessionDescription offer, {
    String? transferSessionId,
  }) async {
    final sessionId = transferSessionId ?? _activeTransferSessionId;
    if (sessionId != null) {
      _resolveSessionForTransfer(sessionId, activate: true);
    }
    final queuedCandidatesBeforeReset =
        WebRTCIncomingCandidateRouter.snapshotQueuedCandidates(_queuedCandidates);
    _logTransferState('offer_handling_started', data: {
      'sdpType': offer.type,
    });
    connectionState.value = '';
    iceConnectionState.value = '';
    iceGatheringState.value = '';
    dataChannelState.value = '';
    _resetConnectionArtifacts(
      reason: 'handle_offer',
      preserveTransferSlot: true,
      preserveSignalingContext: true,
    );
    await _refreshTurnConfiguration();
    final config = _buildRtcConfiguration(
      connectionProfile: _session.connectionProfile,
    );
    final peerConnection = await createPeerConnection(config);
    _peerConnection = peerConnection;
    _logTransferState('peer_connection_created_for_offer', data: {
      'connectionProfile': _session.connectionProfile.name,
      'iceTransportPolicy': config['iceTransportPolicy'],
      'iceCandidatePoolSize': config['iceCandidatePoolSize'],
    });
    _bindPeerConnectionHandlers();

    if (queuedCandidatesBeforeReset.isNotEmpty) {
      WebRTCIncomingCandidateRouter.restoreQueuedCandidates(
        _queuedCandidates,
        queuedCandidatesBeforeReset,
      );
      _logTransferState('candidate_queue_restored_after_offer_reset', data: {
        'restoredCount': queuedCandidatesBeforeReset.length,
      });
    }

    if (!identical(_peerConnection, peerConnection)) {
      Get.log('WebRTC: Offer handling aborted because peer connection changed');
      _logTransferState('offer_handling_aborted_stale_peer', data: {
        'sdpType': offer.type,
      });
      unawaited(peerConnection.close());
      return;
    }

    if (!_isValidRemoteSessionDescription(offer, context: 'offer')) {
      _resetConnectionArtifacts(
        reason: 'offer_rejected_invalid_sdp',
        preserveTransferSlot: true,
        preserveSignalingContext: true,
        targetTransferSessionId: sessionId,
      );
      return;
    }

    await peerConnection.setRemoteDescription(offer);
    _logTransferState('remote_description_set', data: {
      'sdpType': offer.type,
    });
    await _flushCandidateQueue();
    if (!identical(_peerConnection, peerConnection)) {
      Get.log(
          'WebRTC: Offer handling aborted after remote description because peer changed');
      _logTransferState('offer_handling_aborted_after_remote_description',
          data: {
            'sdpType': offer.type,
          });
      unawaited(peerConnection.close());
      return;
    }

    final answer = await peerConnection.createAnswer();
    await peerConnection.setLocalDescription(answer);
    _logTransferState('answer_created', data: {
      'sdpType': answer.type,
    });

    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        sessionId != null) {
      await _signaling?.sendAnswer(
        _remoteUserId!,
        _remoteDeviceId!,
        _myDeviceId!,
        sessionId,
        WebRTCAnswerSignal(
          senderId: _signaling?.userId ?? '',
          senderDeviceId: _myDeviceId!,
          transferId: sessionId,
          timestamp: DateTime.now().millisecondsSinceEpoch,
          sdp: answer.sdp ?? '',
          sdpType: answer.type ?? 'answer',
        ),
      );
      _logTransferState('answer_sent');
    }
  }

  Future<void> _handleAnswer(
    RTCSessionDescription answer, {
    String? transferSessionId,
  }) async {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    if (_peerConnection == null) {
      _logTransferState('answer_ignored_no_peer_connection');
      return;
    }

    final existing = await _peerConnection!.getRemoteDescription();
    if (existing != null) {
      Get.log('WebRTC: Ignoring duplicate answer (already in stable state)');
      _logTransferState('answer_ignored_duplicate', data: {
        'existingType': existing.type,
      });
      return;
    }

    if (!_isValidRemoteSessionDescription(answer, context: 'answer')) {
      return;
    }

    await _peerConnection!.setRemoteDescription(answer);
    _logTransferState('answer_applied', data: {
      'sdpType': answer.type,
    });
    await _flushCandidateQueue();
  }
}
