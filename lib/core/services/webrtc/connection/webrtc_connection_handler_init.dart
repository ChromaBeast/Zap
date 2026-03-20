part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerInit on WebRTCManager {
  /// Initializes the WebRTC connection handler with the local device ID.
  /// Sets up signaling listeners for offers, answers, and ICE candidates.
  Future<void> init(String myDeviceId) async {
    _myDeviceId = myDeviceId;
    _isInitiator = false;
    _logTransferState('signaling_init', data: {
      'listenDeviceId': myDeviceId,
    });

    _signaling?.onOffer = (data) async {
      Get.log(
          'WebRTC: Received offer from ${data.senderDeviceId} (User: ${data.senderId})');
      _remoteDeviceId = data.senderDeviceId;
      _remoteUserId = data.senderId;
      final transferId = data.transferId;
      if (transferId == _activeTransferSessionId &&
          _lastReceivedOfferSdp == data.sdp) {
        Get.log('WebRTC: Duplicate offer for active session, ignoring');
        _logTransferState('offer_ignored_duplicate',
            transferId: transferId,
            data: {
              'activeSessionId': _activeTransferSessionId,
            });
        return;
      }
      if (hasConflictingSession(transferId)) {
        Get.log('WebRTC: Conflicting session already active, ignoring offer');
        _logTransferState('offer_ignored_conflicting_session',
            transferId: transferId,
            data: {
              'activeSessionId': _activeTransferSessionId,
            });
        return;
      }
      _markPendingOfferTransfer(transferId);
      _logTransferState('offer_received', transferId: transferId, data: {
        'senderDeviceId': _remoteDeviceId,
        'senderUserId': _remoteUserId,
      });
      final isValid = await _validateSession(
        senderUid: _remoteUserId!,
        transferId: transferId,
        recipientDeviceId: _myDeviceId,
        senderDeviceIdFromSignal: _remoteDeviceId,
      );
      if (!isValid) {
        Get.log('WebRTC: Invalid session for offer, ignoring');
        _clearPendingOfferTransfer(transferId,
            reason: 'invalid_session_rejected');
        _logTransferState('offer_rejected_invalid_session',
            transferId: transferId);
        return;
      }
      _activateTransferSession(transferId);
      _lastReceivedOfferSdp = data.sdp;
      final offer = RTCSessionDescription(data.sdp, data.sdpType);
      await _handleOffer(offer);
    };

    _signaling?.onAnswer = (data) async {
      Get.log('WebRTC: Received answer');
      final transferId = data.transferId;
      if (transferId != _activeTransferSessionId) {
        Get.log('WebRTC: Answer transferId mismatch, ignoring');
        _logTransferState('answer_mismatch', transferId: transferId, data: {
          'activeSessionId': _activeTransferSessionId,
        });
        return;
      }
      _logTransferState('answer_received', transferId: transferId);
      final answer = RTCSessionDescription(data.sdp, data.sdpType);
      await _handleAnswer(answer);
    };

    _signaling?.onIceCandidate = (data) async {
      final transferId = data.transferId;

      final candidate = RTCIceCandidate(
        data.candidate,
        data.sdpMid,
        data.sdpMLineIndex,
      );

      if (transferId == _activeTransferSessionId) {
        _logTransferState('candidate_received', transferId: transferId, data: {
          'candidateType':
              RegExp(r'typ ([a-zA-Z0-9]+)').firstMatch(data.candidate)?.group(1) ??
                  'unknown',
          'candidateProtocol':
              RegExp(r'candidate:\S+ \d+ ([a-zA-Z0-9]+) \d+')
                      .firstMatch(data.candidate)
                      ?.group(1)
                      ?.toLowerCase() ??
                  'unknown',
          'candidateAddress':
              RegExp(r'candidate:\S+ \d+ \S+ \d+ (\S+) \d+ typ \S+')
                  .firstMatch(data.candidate)
                  ?.group(1),
          'candidateRelatedAddress':
              RegExp(r'raddr (\S+)').firstMatch(data.candidate)?.group(1),
        });
        await _handleRemoteCandidate(candidate);
        return;
      }

      if (_pendingOfferTransferIds.contains(transferId)) {
        Get.log(
            'WebRTC: Candidate arrived before session activation, buffering');
        _bufferPreSessionCandidate(
          transferId,
          candidate,
          stage: 'candidate_buffered_pending_offer',
        );
        return;
      }

      if (_activeTransferSessionId == null &&
          !_isInitiator &&
          _activeTransferSlot != null) {
        Get.log('WebRTC: Candidate arrived before offer validation, buffering');
        _bufferPreSessionCandidate(
          transferId,
          candidate,
          stage: 'candidate_buffered_pre_validation',
        );
        return;
      }

      Get.log('WebRTC: Candidate transferId mismatch, ignoring');
      _logTransferState('candidate_mismatch', transferId: transferId, data: {
        'activeSessionId': _activeTransferSessionId,
      });
      return;
    };

    if (_signaling != null) await _signaling!.listen(myDeviceId);
    Get.log('WebRTC: Listening for signals on device $myDeviceId');
    _logTransferState('signaling_listening', data: {
      'listenDeviceId': myDeviceId,
    });
  }
}
