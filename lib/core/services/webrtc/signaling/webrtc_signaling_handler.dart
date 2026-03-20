part of '../webrtc_manager.dart';

extension WebRTCSignalingHandler on WebRTCManager {
  Future<void> _handleOffer(RTCSessionDescription offer) async {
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
    final peerConnection = await createPeerConnection(_config);
    _peerConnection = peerConnection;
    _logTransferState('peer_connection_created_for_offer');
    _bindPeerConnectionHandlers();

    if (!identical(_peerConnection, peerConnection)) {
      Get.log('WebRTC: Offer handling aborted because peer connection changed');
      _logTransferState('offer_handling_aborted_stale_peer', data: {
        'sdpType': offer.type,
      });
      unawaited(peerConnection.close());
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
      _logTransferState('offer_handling_aborted_after_remote_description', data: {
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
        _activeTransferSessionId != null) {
      await _signaling?.sendAnswer(
        _remoteUserId!,
        _remoteDeviceId!,
        _myDeviceId!,
        _activeTransferSessionId!,
        WebRTCAnswerSignal(
          senderId: _signaling?.userId ?? '',
          senderDeviceId: _myDeviceId!,
          transferId: _activeTransferSessionId!,
          timestamp: DateTime.now().millisecondsSinceEpoch,
          sdp: answer.sdp ?? '',
          sdpType: answer.type ?? 'answer',
        ),
      );
      _logTransferState('answer_sent');
    }
  }

  Future<void> _handleAnswer(RTCSessionDescription answer) async {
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

    await _peerConnection!.setRemoteDescription(answer);
    _logTransferState('answer_applied', data: {
      'sdpType': answer.type,
    });
    await _flushCandidateQueue();
  }

  Future<void> _handleRemoteCandidate(RTCIceCandidate candidate) async {
    final candidateType = _candidateType(candidate);
    final candidateAddress = _candidateAddress(candidate);
    if (!_allowPrivateHostCandidates &&
        candidateType == 'host' &&
        _isPrivateCandidateAddress(candidateAddress)) {
      _logTransferState('candidate_dropped_private_host', data: {
        'candidateType': candidateType,
        'candidateAddress': candidateAddress,
      });
      return;
    }

    if (_peerConnection == null) {
      Get.log('WebRTC: PC not ready, queueing candidate');
      _queuedCandidates.add(candidate);
      _logTransferState('candidate_queued_no_peer_connection', data: {
        'candidateType': candidateType,
        'candidateAddress': candidateAddress,
        'queuedCount': _queuedCandidates.length,
      });
      return;
    }

    try {
      final remoteDesc = await _peerConnection!.getRemoteDescription();
      if (remoteDesc == null) {
        Get.log('WebRTC: Remote description not set, queueing candidate');
        _queuedCandidates.add(candidate);
        _logTransferState('candidate_queued_no_remote_description', data: {
          'candidateType': candidateType,
          'candidateAddress': candidateAddress,
          'queuedCount': _queuedCandidates.length,
        });
        return;
      }

      await _peerConnection!.addCandidate(candidate);
      Get.log('WebRTC: Candidate added successfully');
      _logTransferState('candidate_added', data: {
        'candidateType': candidateType,
        'candidateProtocol': _candidateProtocol(candidate),
        'candidateAddress': candidateAddress,
        'candidateRelatedAddress': _candidateRelatedAddress(candidate),
      });
    } catch (e) {
      Get.log('WebRTC: Error checking desc or adding candidate: $e');
      _queuedCandidates.add(candidate);
      _logTransferState('candidate_add_failed', data: {
        'candidateType': candidateType,
        'candidateProtocol': _candidateProtocol(candidate),
        'candidateAddress': candidateAddress,
        'candidateRelatedAddress': _candidateRelatedAddress(candidate),
        'error': e.toString(),
        'queuedCount': _queuedCandidates.length,
      });
    }
  }

  Future<void> _flushCandidateQueue() async {
    if (_queuedCandidates.isNotEmpty && _peerConnection != null) {
      Get.log('Flushing ${_queuedCandidates.length} queued candidates');
      _logTransferState('candidate_flush_started', data: {
        'queuedCount': _queuedCandidates.length,
      });
      for (var candidate in _queuedCandidates) {
        try {
          await _peerConnection!.addCandidate(candidate);
          _logTransferState('candidate_flushed', data: {
            'candidateType': _candidateType(candidate),
            'candidateProtocol': _candidateProtocol(candidate),
            'candidateAddress': _candidateAddress(candidate),
            'candidateRelatedAddress': _candidateRelatedAddress(candidate),
          });
        } catch (e) {
          Get.log('WebRTC: Error flushing candidate: $e');
          _logTransferState('candidate_flush_failed', data: {
            'candidateType': _candidateType(candidate),
            'candidateProtocol': _candidateProtocol(candidate),
            'candidateAddress': _candidateAddress(candidate),
            'candidateRelatedAddress': _candidateRelatedAddress(candidate),
            'error': e.toString(),
          });
        }
      }
      _queuedCandidates.clear();
      _logTransferState('candidate_flush_completed');
    }
  }

  String? _candidateAddress(RTCIceCandidate candidate) {
    final raw = candidate.candidate ?? '';
    final match = RegExp(r'candidate:\S+ \d+ \S+ \d+ (\S+) \d+ typ \S+')
        .firstMatch(raw);
    return match?.group(1);
  }

  bool _isPrivateCandidateAddress(String? address) {
    if (address == null || address.isEmpty) return false;
    final normalized = address
        .replaceAll('[', '')
        .replaceAll(']', '')
        .trim()
        .toLowerCase();

    if (normalized.startsWith('10.') ||
        normalized.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[0-1])\.').hasMatch(normalized) ||
        RegExp(r'^100\.(6[4-9]|[7-9]\d|1[01]\d|12[0-7])\.').hasMatch(normalized)) {
      return true;
    }

    if (normalized == 'localhost' ||
        normalized.startsWith('127.') ||
        normalized == '::1' ||
        normalized.startsWith('fd') ||
        normalized.startsWith('fc') ||
        normalized.startsWith('fe80:')) {
      return true;
    }

    return false;
  }
}
