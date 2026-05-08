part of '../webrtc_manager.dart';

extension WebRTCSignalingHandlerCandidates on WebRTCManager {
  static const int _maxQueuedCandidates = 500;

  bool _enqueueCandidate(
    WebRTCTransferSession session,
    RTCIceCandidate candidate, {
    required String reason,
    String? transferSessionId,
  }) {
    if (session.queuedCandidates.length >= _maxQueuedCandidates) {
      AppResources.log(
          'WebRTC: Candidate queue limit reached ($_maxQueuedCandidates), dropping candidate');
      _logTransferState('candidate_queue_limit_exceeded',
          transferId: transferSessionId,
          data: {
            'reason': reason,
            'maxQueuedCandidates': _maxQueuedCandidates,
            'queuedCount': session.queuedCandidates.length,
          });
      return false;
    }

    session.queuedCandidates.add(candidate);
    return true;
  }

  Future<void> _handleRemoteCandidate(
    RTCIceCandidate candidate, {
    String? transferSessionId,
  }) async {
    final session = transferSessionId == null
        ? _session
        : _sessionStore.sessionFor(transferSessionId);
    if (session == null) {
      _logTransferState('candidate_ignored_missing_session',
          transferId: transferSessionId);
      return;
    }
    final candidateType = _candidateType(candidate);
    final candidateAddress = _candidateAddress(candidate);
    final candidateProtocol = _candidateProtocol(candidate);
    final candidateRelatedAddress = _candidateRelatedAddress(candidate);
    final isPrivateCandidateAddress =
        _isPrivateCandidateAddress(candidateAddress);
    final isHostCandidate = candidateType == 'host';
    if (!session.allowPrivateHostCandidates &&
        candidateType == 'host' &&
        isPrivateCandidateAddress) {
      _logTransferState('candidate_dropped_private_host',
          transferId: transferSessionId,
          data: {
            'candidateType': candidateType,
            'candidateProtocol': candidateProtocol,
            'candidateAddress': candidateAddress,
            'candidateRelatedAddress': candidateRelatedAddress,
            'isPrivateCandidateAddress': isPrivateCandidateAddress,
            'isHostCandidate': isHostCandidate,
            'allowPrivateHostCandidates': session.allowPrivateHostCandidates,
          });
      return;
    }

    final peerConnection = session.peerConnection;
    if (peerConnection == null) {
      AppResources.log('WebRTC: PC not ready, queueing candidate');
      if (!_enqueueCandidate(
        session,
        candidate,
        reason: 'peer_connection_null',
        transferSessionId: transferSessionId,
      )) {
        return;
      }
      _logTransferState('candidate_queued_no_peer_connection',
          transferId: transferSessionId,
          data: {
            'candidateType': candidateType,
            'candidateProtocol': candidateProtocol,
            'candidateAddress': candidateAddress,
            'candidateRelatedAddress': candidateRelatedAddress,
            'isPrivateCandidateAddress': isPrivateCandidateAddress,
            'isHostCandidate': isHostCandidate,
            'allowPrivateHostCandidates': session.allowPrivateHostCandidates,
            'queuedCount': session.queuedCandidates.length,
          });
      return;
    }

    try {
      final remoteDesc = await peerConnection.getRemoteDescription();
      if (remoteDesc == null) {
        AppResources.log('WebRTC: Remote description not set, queueing candidate');
        if (!_enqueueCandidate(
          session,
          candidate,
          reason: 'remote_description_missing',
          transferSessionId: transferSessionId,
        )) {
          return;
        }
        _logTransferState('candidate_queued_no_remote_description',
            transferId: transferSessionId,
            data: {
              'candidateType': candidateType,
              'candidateProtocol': candidateProtocol,
              'candidateAddress': candidateAddress,
              'candidateRelatedAddress': candidateRelatedAddress,
              'isPrivateCandidateAddress': isPrivateCandidateAddress,
              'isHostCandidate': isHostCandidate,
              'allowPrivateHostCandidates': session.allowPrivateHostCandidates,
              'remoteDescriptionType': null,
              'queuedCount': session.queuedCandidates.length,
            });
        return;
      }

      await peerConnection.addCandidate(candidate);
      AppResources.log('WebRTC: Candidate added successfully');
      _logTransferState('candidate_added',
          transferId: transferSessionId,
          data: {
            'candidateType': candidateType,
            'candidateProtocol': candidateProtocol,
            'candidateAddress': candidateAddress,
            'candidateRelatedAddress': candidateRelatedAddress,
            'isPrivateCandidateAddress': isPrivateCandidateAddress,
            'isHostCandidate': isHostCandidate,
            'allowPrivateHostCandidates': session.allowPrivateHostCandidates,
            'remoteDescriptionType': remoteDesc.type,
          });
    } catch (e) {
      AppResources.log('WebRTC: Error checking desc or adding candidate: $e');
      if (!_enqueueCandidate(
        session,
        candidate,
        reason: 'candidate_add_failed',
        transferSessionId: transferSessionId,
      )) {
        return;
      }
      _logTransferState('candidate_add_failed',
          transferId: transferSessionId,
          data: {
            'candidateType': candidateType,
            'candidateProtocol': candidateProtocol,
            'candidateAddress': candidateAddress,
            'candidateRelatedAddress': candidateRelatedAddress,
            'isPrivateCandidateAddress': isPrivateCandidateAddress,
            'isHostCandidate': isHostCandidate,
            'allowPrivateHostCandidates': session.allowPrivateHostCandidates,
            'error': e.toString(),
            'queuedCount': session.queuedCandidates.length,
          });
    }
  }

  Future<void> _flushCandidateQueue({String? transferSessionId}) async {
    final session = transferSessionId == null
        ? _session
        : _sessionStore.sessionFor(transferSessionId);
    if (session == null) {
      _logTransferState('candidate_flush_skipped_missing_session',
          transferId: transferSessionId);
      return;
    }
    final peerConnection = session.peerConnection;
    if (session.queuedCandidates.isEmpty || peerConnection == null) return;

    AppResources.log('Flushing ${session.queuedCandidates.length} queued candidates');
    _logTransferState('candidate_flush_started',
        transferId: transferSessionId,
        data: {
          'queuedCount': session.queuedCandidates.length,
        });
    for (final candidate
        in List<RTCIceCandidate>.of(session.queuedCandidates)) {
      try {
        final candidateType = _candidateType(candidate);
        final candidateAddress = _candidateAddress(candidate);
        final candidateProtocol = _candidateProtocol(candidate);
        final candidateRelatedAddress = _candidateRelatedAddress(candidate);
        final isPrivateCandidateAddress =
            _isPrivateCandidateAddress(candidateAddress);
        final isHostCandidate = candidateType == 'host';
        await peerConnection.addCandidate(candidate).timeout(
              const Duration(seconds: 5),
            );
        _logTransferState('candidate_flushed',
            transferId: transferSessionId,
            data: {
              'candidateType': candidateType,
              'candidateProtocol': candidateProtocol,
              'candidateAddress': candidateAddress,
              'candidateRelatedAddress': candidateRelatedAddress,
              'isPrivateCandidateAddress': isPrivateCandidateAddress,
              'isHostCandidate': isHostCandidate,
              'allowPrivateHostCandidates': session.allowPrivateHostCandidates,
            });
      } catch (e) {
        AppResources.log('WebRTC: Error flushing candidate: $e');
        _logTransferState('candidate_flush_failed',
            transferId: transferSessionId,
            data: {
              'candidateType': _candidateType(candidate),
              'candidateProtocol': _candidateProtocol(candidate),
              'candidateAddress': _candidateAddress(candidate),
              'candidateRelatedAddress': _candidateRelatedAddress(candidate),
              'error': e.toString(),
            });
      }
    }
    session.queuedCandidates.clear();
    _logTransferState('candidate_flush_completed',
        transferId: transferSessionId);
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
