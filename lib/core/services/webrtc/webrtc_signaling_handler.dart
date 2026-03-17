part of 'webrtc_manager.dart';

extension WebRTCSignalingHandler on WebRTCManager {
  Future<void> _handleOffer(RTCSessionDescription offer) async {
    await _peerConnection?.close();
    _peerConnection = null;
    _peerConnection = await createPeerConnection(_config);

    _peerConnection!.onConnectionState = (state) {
      Get.log('WebRTC: Connection state changed: $state');
      connectionState.value = state.toString();
    };
    _peerConnection!.onIceConnectionState = (state) {
      Get.log('WebRTC: ICE Connection state changed: $state');
      iceConnectionState.value = state.toString();
    };
    _peerConnection!.onIceGatheringState = (state) {
      Get.log('WebRTC: ICE Gathering state changed: $state');
      iceGatheringState.value = state.toString();
    };

    _peerConnection!.onDataChannel = (channel) {
      _setupDataChannel(channel);
    };

    _peerConnection!.onIceCandidate = (candidate) {
      if (_myDeviceId != null &&
          _remoteDeviceId != null &&
          _remoteUserId != null &&
          _activeTransferSessionId != null) {
        _signaling?.sendCandidate(
          _remoteUserId!,
          _remoteDeviceId!,
          _myDeviceId!,
          _activeTransferSessionId!,
          {
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid,
            'sdpMLineIndex': candidate.sdpMLineIndex,
          },
        );
      }
    };

    await _peerConnection!.setRemoteDescription(offer);
    await _flushCandidateQueue(); // Flush candidates AFTER remote description is set
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        _activeTransferSessionId != null) {
      await _signaling?.sendAnswer(
        _remoteUserId!,
        _remoteDeviceId!,
        _myDeviceId!,
        _activeTransferSessionId!,
        {
          'sdp': answer.sdp,
          'sdpType': answer.type,
        },
      );
    }
  }

  Future<void> _handleAnswer(RTCSessionDescription answer) async {
    if (_peerConnection == null) return;

    final existing = await _peerConnection!.getRemoteDescription();
    if (existing != null) {
      Get.log('WebRTC: Ignoring duplicate answer (already in stable state)');
      return;
    }

    await _peerConnection!.setRemoteDescription(answer);
    await _flushCandidateQueue();
  }

  Future<void> _handleRemoteCandidate(RTCIceCandidate candidate) async {
    if (_peerConnection == null) {
      Get.log('WebRTC: PC not ready, queueing candidate');
      _queuedCandidates.add(candidate);
      return;
    }

    try {
      final remoteDesc = await _peerConnection!.getRemoteDescription();
      if (remoteDesc == null) {
        Get.log('WebRTC: Remote description not set, queueing candidate');
        _queuedCandidates.add(candidate);
        return;
      }

      await _peerConnection!.addCandidate(candidate);
      Get.log('WebRTC: Candidate added successfully');
    } catch (e) {
      Get.log('WebRTC: Error checking desc or adding candidate: $e');
      _queuedCandidates.add(candidate); // Fallback queue
    }
  }

  Future<void> _flushCandidateQueue() async {
    if (_queuedCandidates.isNotEmpty && _peerConnection != null) {
      Get.log('Flushing ${_queuedCandidates.length} queued candidates');
      for (var candidate in _queuedCandidates) {
        try {
          await _peerConnection!.addCandidate(candidate);
        } catch (e) {
          Get.log('WebRTC: Error flushing candidate: $e');
        }
      }
      _queuedCandidates.clear();
    }
  }

  Future<bool> _validateSession({
    required String senderUid,
    required String transferId,
    String? recipientDeviceId,
    String? senderDeviceIdFromSignal,
  }) async {
    try {
      final snap =
          await _db.ref('transfer_sessions/$senderUid/$transferId').get();
      if (!snap.exists || snap.value == null) return false;

      final data = Map<String, dynamic>.from(snap.value as Map);
      final recipientUid = data['recipientUid'] as String?;
      if (recipientUid == null) return false;

      final currentUid = (_auth ?? Get.find<AuthService>()).currentUser?.uid;
      if (currentUid == null || recipientUid != currentUid) return false;

      final expiresAt = data['expiresAt'] as int? ?? 0;
      if (expiresAt > 0 &&
          DateTime.now().millisecondsSinceEpoch > expiresAt) {
        return false;
      }

      final allowedRecipientDevice = data['recipientDeviceId'] as String?;
      if (allowedRecipientDevice != null &&
          recipientDeviceId != null &&
          allowedRecipientDevice != recipientDeviceId) {
        return false;
      }

      final expectedSenderDevice = data['senderDeviceId'] as String?;
      if (expectedSenderDevice != null &&
          senderDeviceIdFromSignal != null &&
          expectedSenderDevice != senderDeviceIdFromSignal) {
        return false;
      }

      return true;
    } catch (e) {
      Get.log('WebRTC: Session validation failed: $e');
      return false;
    }
  }
}
