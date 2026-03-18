part of 'webrtc_manager.dart';

extension WebRTCSignalingHandler on WebRTCManager {
  Future<void> _handleOffer(RTCSessionDescription offer) async {
    _logTransferState('offer_handling_started', data: {
      'sdpType': offer.type,
    });
    await _peerConnection?.close();
    _peerConnection = null;
    _peerConnection = await createPeerConnection(_config);
    _logTransferState('peer_connection_created_for_offer');

    _peerConnection!.onConnectionState = (state) {
      Get.log('WebRTC: Connection state changed: $state');
      connectionState.value = state.toString();
      _logTransferState('connection_state_changed', data: {
        'state': state.toString(),
      });
    };
    _peerConnection!.onIceConnectionState = (state) {
      Get.log('WebRTC: ICE Connection state changed: $state');
      iceConnectionState.value = state.toString();
      _logTransferState('ice_connection_state_changed', data: {
        'state': state.toString(),
      });
    };
    _peerConnection!.onIceGatheringState = (state) {
      Get.log('WebRTC: ICE Gathering state changed: $state');
      iceGatheringState.value = state.toString();
      _logTransferState('ice_gathering_state_changed', data: {
        'state': state.toString(),
      });
    };

    _peerConnection!.onDataChannel = (channel) {
      _logTransferState('data_channel_received', data: {
        'label': channel.label,
      });
      _setupDataChannel(channel);
    };

    _peerConnection!.onIceCandidate = (candidate) {
      _logTransferState('local_candidate_generated', data: {
        'candidateType': _candidateType(candidate),
      });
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
    _logTransferState('remote_description_set', data: {
      'sdpType': offer.type,
    });
    await _flushCandidateQueue();
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);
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
        {
          'sdp': answer.sdp,
          'sdpType': answer.type,
        },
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
    if (_peerConnection == null) {
      Get.log('WebRTC: PC not ready, queueing candidate');
      _queuedCandidates.add(candidate);
      _logTransferState('candidate_queued_no_peer_connection', data: {
        'candidateType': _candidateType(candidate),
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
          'candidateType': _candidateType(candidate),
          'queuedCount': _queuedCandidates.length,
        });
        return;
      }

      await _peerConnection!.addCandidate(candidate);
      Get.log('WebRTC: Candidate added successfully');
      _logTransferState('candidate_added', data: {
        'candidateType': _candidateType(candidate),
      });
    } catch (e) {
      Get.log('WebRTC: Error checking desc or adding candidate: $e');
      _queuedCandidates.add(candidate);
      _logTransferState('candidate_add_failed', data: {
        'candidateType': _candidateType(candidate),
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
          });
        } catch (e) {
          Get.log('WebRTC: Error flushing candidate: $e');
          _logTransferState('candidate_flush_failed', data: {
            'candidateType': _candidateType(candidate),
            'error': e.toString(),
          });
        }
      }
      _queuedCandidates.clear();
      _logTransferState('candidate_flush_completed');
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
      if (!snap.exists || snap.value == null) {
        _logTransferState('session_validation_failed_missing_session',
            transferId: transferId, data: {
          'senderUid': senderUid,
        });
        return false;
      }

      final data = Map<String, dynamic>.from(snap.value as Map);
      final recipientUid = data['recipientUid'] as String?;
      if (recipientUid == null) {
        _logTransferState('session_validation_failed_missing_recipient',
            transferId: transferId);
        return false;
      }

      final currentUid = (_auth ?? Get.find<AuthService>()).currentUser?.uid;
      if (currentUid == null || recipientUid != currentUid) {
        _logTransferState('session_validation_failed_wrong_recipient',
            transferId: transferId, data: {
          'expectedRecipientUid': recipientUid,
          'currentUid': currentUid,
        });
        return false;
      }

      final expiresAt = data['expiresAt'] as int? ?? 0;
      if (expiresAt > 0 &&
          DateTime.now().millisecondsSinceEpoch > expiresAt) {
        _logTransferState('session_validation_failed_expired',
            transferId: transferId, data: {
          'expiresAt': expiresAt,
        });
        return false;
      }

      final allowedRecipientDevice = data['recipientDeviceId'] as String?;
      if (allowedRecipientDevice != null &&
          recipientDeviceId != null &&
          allowedRecipientDevice != recipientDeviceId) {
        _logTransferState('session_validation_failed_wrong_device',
            transferId: transferId, data: {
          'expectedRecipientDevice': allowedRecipientDevice,
          'actualRecipientDevice': recipientDeviceId,
        });
        return false;
      }

      final expectedSenderDevice = data['senderDeviceId'] as String?;
      if (expectedSenderDevice != null &&
          senderDeviceIdFromSignal != null &&
          expectedSenderDevice != senderDeviceIdFromSignal) {
        _logTransferState('session_validation_failed_wrong_sender_device',
            transferId: transferId, data: {
          'expectedSenderDevice': expectedSenderDevice,
          'actualSenderDevice': senderDeviceIdFromSignal,
        });
        return false;
      }

      _logTransferState('session_validation_passed', transferId: transferId);
      return true;
    } catch (e) {
      Get.log('WebRTC: Session validation failed: $e');
      _logTransferState('session_validation_exception',
          transferId: transferId, data: {
        'error': e.toString(),
      });
      return false;
    }
  }
}
