part of '../webrtc_manager.dart';

extension WebRTCConnectionCleanup on WebRTCManager {
  bool canReuseTransferSession({
    required String transferSessionId,
    required String targetDeviceId,
    String? targetUserId,
  }) {
    final session = _sessionStore.sessionFor(transferSessionId);
    final peerConnection = session?.peerConnection;
    final dataChannel = session?.dataChannel;
    if (peerConnection == null || dataChannel == null) {
      return false;
    }
    final peerState = peerConnection.connectionState;
    if (peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
        peerState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        dataChannel.state != RTCDataChannelState.RTCDataChannelOpen) {
      return false;
    }
    final sameTarget = session?.remoteDeviceId == targetDeviceId &&
        (targetUserId == null || session?.remoteUserId == targetUserId);
    if (!sameTarget) {
      return false;
    }
    _resolveSessionForTransfer(transferSessionId, activate: true);
    return true;
  }

  Future<void> closeTransferSession({
    required String transferSessionId,
    required String reason,
    bool keepWarm = false,
    bool preserveTransferSlot = false,
  }) async {
    if (keepWarm) {
      _logTransferState('connection_kept_warm',
          transferId: transferSessionId,
          data: {
            'reason': reason,
          });
      return;
    }
    _resetConnectionArtifacts(
      reason: reason,
      preserveTransferSlot: preserveTransferSlot,
      targetTransferSessionId: transferSessionId,
    );
    _sessionStore.removeSession(transferSessionId);
  }

  void _resetConnectionArtifacts({
    required String reason,
    bool preserveTransferSlot = true,
    bool preserveSignalingContext = false,
    String? targetTransferSessionId,
  }) {
    if (targetTransferSessionId == null) {
      final sessionIds = _sessionStore.sessionKeys.toList(growable: false);
      for (final sessionId in sessionIds) {
        _resetConnectionArtifacts(
          reason: reason,
          preserveTransferSlot: preserveTransferSlot,
          preserveSignalingContext: preserveSignalingContext,
          targetTransferSessionId: sessionId,
        );
      }
      if (!preserveTransferSlot) {
        _admissionRegistry.clear();
      }
      if (!preserveSignalingContext) {
        _sessionStore.clear();
      }
      _activeTransferSessionId = null;
      return;
    }

    final sessionId = targetTransferSessionId;
    final targetSession = _sessionStore.sessionFor(sessionId);
    if (targetSession == null) {
      Zap.log(
          'WebRTC: cleanup requested for missing transfer session $sessionId');
      if (!preserveTransferSlot) {
        _admissionRegistry.removeByTransferId(sessionId);
      }
      _logTransferState('connection_artifacts_reset_missing_session', data: {
        'reason': reason,
        'targetTransferSessionId': targetTransferSessionId,
      });
      return;
    }

    final wasCurrentSession = _sessionStore.currentSessionKey == sessionId;
    final previousAdmission = _admissionRegistry.admissionForTransferId(
      sessionId,
    );
    final previousRemoteDeviceId = targetSession.remoteDeviceId;
    final previousRemoteUserId = targetSession.remoteUserId;
    final previousPeerState =
        targetSession.peerConnection?.connectionState?.toString();
    final previousIceState =
        targetSession.peerConnection?.iceConnectionState?.toString();
    final previousDataState = targetSession.dataChannel?.state?.toString();
    final previousDataChannel = targetSession.dataChannel;
    final previousPeerConnection = targetSession.peerConnection;

    if (previousDataChannel != null) {
      previousDataChannel.onMessage = null;
      previousDataChannel.onDataChannelState = null;
      if (previousDataChannel.state !=
          RTCDataChannelState.RTCDataChannelClosed) {
        unawaited(previousDataChannel.close());
      }
    }
    if (previousPeerConnection != null) {
      previousPeerConnection.onConnectionState = null;
      previousPeerConnection.onIceConnectionState = null;
      previousPeerConnection.onIceGatheringState = null;
      previousPeerConnection.onDataChannel = null;
      previousPeerConnection.onIceCandidate = null;
      previousPeerConnection.close();
    }

    targetSession.peerConnection = null;
    targetSession.dataChannel = null;
    if (!preserveSignalingContext) {
      _abandonInterruptedReceive(targetSession, reason: reason);
      targetSession.activeTransferSessionId = null;
      targetSession.remoteDeviceId = null;
      targetSession.remoteUserId = null;
      targetSession.remoteDisplayName = null;
      targetSession.lastReceivedOfferSdp = null;
      targetSession.remoteSupportsCandidateBatching = false;
      targetSession.remoteTransferFeatures = const <String>{};

      targetSession.incomingTransferId = null;
      targetSession.incomingFileName = null;
      targetSession.incomingRelativePath = null;
      targetSession.incomingSha256 = null;
      targetSession.incomingTempPath = null;
      targetSession.expectedSize = 0;
      targetSession.receivedBytes = 0;
      targetSession.fileSink = null;
      targetSession.isCompressed = false;
      _resetIncomingStreamFeatures(targetSession);
      targetSession.webReceivedChunks.clear();

      targetSession.outgoingTransferId = null;
      targetSession.outgoingFileName = null;
      targetSession.outgoingFileSize = 0;
      targetSession.outgoingRelativePath = null;
      targetSession.outgoingSourcePath = null;
      targetSession.outgoingSha256 = null;

      targetSession.cancelRequested = false;
      targetSession.cancelActor = null;
      targetSession.cancelReason = null;
      targetSession.cancelTransferId = null;
    }
    targetSession.bufferedIncomingRequest = null;
    // Fail anyone still waiting, rather than leaving a sender on its 5-minute
    // acceptance timeout after the connection is gone.
    final acceptance = targetSession.transferAcceptanceCompleter;
    targetSession.transferAcceptanceCompleter = null;
    if (acceptance != null && !acceptance.isCompleted) {
      acceptance.completeError(StateError('Connection closed: $reason'));
      acceptance.future.ignore();
    }
    final handshake = targetSession.cryptoHandshakeCompleter;
    targetSession.cryptoHandshakeCompleter = null;
    if (handshake != null && !handshake.isCompleted) {
      handshake.completeError(StateError('Connection closed: $reason'));
      handshake.future.ignore();
    }
    targetSession.pendingCryptoKeyPair = null;
    targetSession.cryptoState?.cipherPool?.dispose();
    targetSession.cryptoState = null;
    targetSession.cryptoTransferId = null;
    targetSession.outgoingChunkIndex = 0;
    targetSession.incomingChunkIndex = 0;

    // Clean up flow control fields
    final flowCompleter = targetSession.flowControlCompleter;
    targetSession.flowControlCompleter = null;
    if (flowCompleter != null && !flowCompleter.isCompleted) {
      flowCompleter.complete();
    }
    targetSession.isPausedByRemote = false;
    targetSession.isSenderPaused = false;
    targetSession.pendingWriteBytes = 0;

    targetSession.endSignalPending = false;
    targetSession.bufferedIncomingChunks.clear();
    targetSession.decryptedWriteBuffer.clear();
    targetSession.incomingDigest?.dispose();
    targetSession.incomingDigest = null;
    targetSession.dataChannelOpenListeners.clear();
    targetSession.preGeneratedCryptoKeyPair = null;
    targetSession.queuedCandidates.clear();
    targetSession.preSessionCandidates.clear();
    targetSession.pendingOfferTransferIds.clear();
    targetSession.lastSelectedIcePairLogKey = null;
    targetSession.allowPrivateHostCandidates = true;
    _clearSessionConnectionSnapshot(targetSession);

    if (!preserveTransferSlot) {
      final hadAdmission =
          _admissionRegistry.admissionForTransferId(sessionId) != null;
      _admissionRegistry.removeByTransferId(sessionId);
      if (!hadAdmission) {
        Zap.log('WebRTC: cleanup could not find transfer slot for $sessionId');
        _logTransferState('connection_cleanup_missing_transfer_slot', data: {
          'targetTransferSessionId': sessionId,
          'reason': reason,
        });
      }
    }

    if (wasCurrentSession) {
      if (preserveSignalingContext) {
        _syncConnectionObservablesFrom(targetSession);
      } else {
        _activeTransferSessionId =
            _fallbackTransferSessionId(excludingTransferId: sessionId);
      }
    }

    _logTransferState('connection_artifacts_reset', data: {
      'reason': reason,
      'preserveTransferSlot': preserveTransferSlot,
      'preserveSignalingContext': preserveSignalingContext,
      'targetTransferSessionId': targetTransferSessionId,
      'previousSessionId': sessionId,
      'previousTransferSlot': previousAdmission?.context,
      'previousTransferKind': previousAdmission?.kind.name,
      'previousTransferId': previousAdmission?.transferId,
      'previousRemoteDeviceId': previousRemoteDeviceId,
      'previousRemoteUserId': previousRemoteUserId,
      'previousPeerState': previousPeerState,
      'previousIceState': previousIceState,
      'previousDataState': previousDataState,
    });

    if (!hasActiveTransfers) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed) {
        if (Zap.isRegistered<DeviceService>()) {
          unawaited(Zap.find<DeviceService>().goOffline());
        }
        if (Zap.isRegistered<FriendsService>()) {
          Zap.find<FriendsService>().stopListening();
        }
      }
    }
  }
}
