part of '../webrtc_manager.dart';

extension WebRTCSignalingHandlerCandidates on WebRTCManager {
  static const int _maxQueuedCandidates = 500;

  bool _enqueueCandidate(
    RTCIceCandidate candidate, {
    required String reason,
  }) {
    if (_queuedCandidates.length >= _maxQueuedCandidates) {
      Get.log(
          'WebRTC: Candidate queue limit reached ($_maxQueuedCandidates), dropping candidate');
      _logTransferState('candidate_queue_limit_exceeded', data: {
        'reason': reason,
        'maxQueuedCandidates': _maxQueuedCandidates,
        'queuedCount': _queuedCandidates.length,
      });
      return false;
    }

    _queuedCandidates.add(candidate);
    return true;
  }

  Future<void> _handleRemoteCandidate(RTCIceCandidate candidate) async {
    final candidateType = _candidateType(candidate);
    final candidateAddress = _candidateAddress(candidate);
    final candidateProtocol = _candidateProtocol(candidate);
    final candidateRelatedAddress = _candidateRelatedAddress(candidate);
    final isPrivateCandidateAddress =
        _isPrivateCandidateAddress(candidateAddress);
    final isHostCandidate = candidateType == 'host';
    if (!_allowPrivateHostCandidates &&
        candidateType == 'host' &&
        isPrivateCandidateAddress) {
      _logTransferState('candidate_dropped_private_host', data: {
        'candidateType': candidateType,
        'candidateProtocol': candidateProtocol,
        'candidateAddress': candidateAddress,
        'candidateRelatedAddress': candidateRelatedAddress,
        'isPrivateCandidateAddress': isPrivateCandidateAddress,
        'isHostCandidate': isHostCandidate,
        'allowPrivateHostCandidates': _allowPrivateHostCandidates,
      });
      return;
    }

    if (_peerConnection == null) {
      Get.log('WebRTC: PC not ready, queueing candidate');
      if (!_enqueueCandidate(candidate, reason: 'peer_connection_null')) {
        return;
      }
      _logTransferState('candidate_queued_no_peer_connection', data: {
        'candidateType': candidateType,
        'candidateProtocol': candidateProtocol,
        'candidateAddress': candidateAddress,
        'candidateRelatedAddress': candidateRelatedAddress,
        'isPrivateCandidateAddress': isPrivateCandidateAddress,
        'isHostCandidate': isHostCandidate,
        'allowPrivateHostCandidates': _allowPrivateHostCandidates,
        'queuedCount': _queuedCandidates.length,
      });
      return;
    }

    try {
      final remoteDesc = await _peerConnection!.getRemoteDescription();
      if (remoteDesc == null) {
        Get.log('WebRTC: Remote description not set, queueing candidate');
        if (!_enqueueCandidate(candidate,
            reason: 'remote_description_missing')) {
          return;
        }
        _logTransferState('candidate_queued_no_remote_description', data: {
          'candidateType': candidateType,
          'candidateProtocol': candidateProtocol,
          'candidateAddress': candidateAddress,
          'candidateRelatedAddress': candidateRelatedAddress,
          'isPrivateCandidateAddress': isPrivateCandidateAddress,
          'isHostCandidate': isHostCandidate,
          'allowPrivateHostCandidates': _allowPrivateHostCandidates,
          'remoteDescriptionType': null,
          'queuedCount': _queuedCandidates.length,
        });
        return;
      }

      await _peerConnection!.addCandidate(candidate);
      Get.log('WebRTC: Candidate added successfully');
      _logTransferState('candidate_added', data: {
        'candidateType': candidateType,
        'candidateProtocol': candidateProtocol,
        'candidateAddress': candidateAddress,
        'candidateRelatedAddress': candidateRelatedAddress,
        'isPrivateCandidateAddress': isPrivateCandidateAddress,
        'isHostCandidate': isHostCandidate,
        'allowPrivateHostCandidates': _allowPrivateHostCandidates,
        'remoteDescriptionType': remoteDesc.type,
      });
    } catch (e) {
      Get.log('WebRTC: Error checking desc or adding candidate: $e');
      if (!_enqueueCandidate(candidate, reason: 'candidate_add_failed')) {
        return;
      }
      _logTransferState('candidate_add_failed', data: {
        'candidateType': candidateType,
        'candidateProtocol': candidateProtocol,
        'candidateAddress': candidateAddress,
        'candidateRelatedAddress': candidateRelatedAddress,
        'isPrivateCandidateAddress': isPrivateCandidateAddress,
        'isHostCandidate': isHostCandidate,
        'allowPrivateHostCandidates': _allowPrivateHostCandidates,
        'error': e.toString(),
        'queuedCount': _queuedCandidates.length,
      });
    }
  }

  Future<void> _flushCandidateQueue() async {
    if (_queuedCandidates.isEmpty || _peerConnection == null) return;

    Get.log('Flushing ${_queuedCandidates.length} queued candidates');
    _logTransferState('candidate_flush_started', data: {
      'queuedCount': _queuedCandidates.length,
    });
    for (final candidate in List<RTCIceCandidate>.of(_queuedCandidates)) {
      try {
        final candidateType = _candidateType(candidate);
        final candidateAddress = _candidateAddress(candidate);
        final candidateProtocol = _candidateProtocol(candidate);
        final candidateRelatedAddress = _candidateRelatedAddress(candidate);
        final isPrivateCandidateAddress =
            _isPrivateCandidateAddress(candidateAddress);
        final isHostCandidate = candidateType == 'host';
        await _peerConnection!
            .addCandidate(candidate)
            .timeout(const Duration(seconds: 5));
        _logTransferState('candidate_flushed', data: {
          'candidateType': candidateType,
          'candidateProtocol': candidateProtocol,
          'candidateAddress': candidateAddress,
          'candidateRelatedAddress': candidateRelatedAddress,
          'isPrivateCandidateAddress': isPrivateCandidateAddress,
          'isHostCandidate': isHostCandidate,
          'allowPrivateHostCandidates': _allowPrivateHostCandidates,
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

  String? _candidateAddress(RTCIceCandidate candidate) {
    final raw = candidate.candidate ?? '';
    final match =
        RegExp(r'candidate:\S+ \d+ \S+ \d+ (\S+) \d+ typ \S+').firstMatch(raw);
    return match?.group(1);
  }

  bool _isPrivateCandidateAddress(String? address) {
    if (address == null || address.isEmpty) return false;
    final normalized =
        address.replaceAll('[', '').replaceAll(']', '').trim().toLowerCase();

    if (normalized.startsWith('10.') ||
        normalized.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[0-1])\.').hasMatch(normalized) ||
        RegExp(r'^100\.(6[4-9]|[7-9]\d|1[01]\d|12[0-7])\.')
            .hasMatch(normalized)) {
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
