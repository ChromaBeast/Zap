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
      _resetAllConnectionArtifacts(
        reason: reason,
        preserveTransferSlot: preserveTransferSlot,
        preserveSignalingContext: preserveSignalingContext,
      );
      return;
    }

    final sessionId = targetTransferSessionId;
    final targetSession = _sessionStore.sessionFor(sessionId);
    if (targetSession == null) {
      _cleanupMissingSession(
        sessionId,
        reason: reason,
        preserveTransferSlot: preserveTransferSlot,
      );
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

    _closeTransportHandles(previousDataChannel, previousPeerConnection);

    targetSession.peerConnection = null;
    targetSession.dataChannel = null;
    if (!preserveSignalingContext) {
      _clearTransferContext(targetSession, reason: reason);
    }
    _resetSessionRuntimeState(targetSession, reason: reason);

    if (!preserveTransferSlot) _releaseTransferSlot(sessionId, reason: reason);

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

    _goOfflineIfIdleInBackground();
  }

  void _cleanupMissingSession(
    String sessionId, {
    required String reason,
    required bool preserveTransferSlot,
  }) {
    Zap.log(
        'WebRTC: cleanup requested for missing transfer session $sessionId');
    if (!preserveTransferSlot) {
      _admissionRegistry.removeByTransferId(sessionId);
    }
    _logTransferState('connection_artifacts_reset_missing_session', data: {
      'reason': reason,
      'targetTransferSessionId': sessionId,
    });
  }

  void _resetAllConnectionArtifacts({
    required String reason,
    required bool preserveTransferSlot,
    required bool preserveSignalingContext,
  }) {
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
  }

  /// Detaches callbacks so a closing channel or connection cannot reach the
  /// session again, then closes them.
  void _closeTransportHandles(
    RTCDataChannel? dataChannel,
    RTCPeerConnection? peerConnection,
  ) {
    if (dataChannel != null) {
      dataChannel.onMessage = null;
      dataChannel.onDataChannelState = null;
      if (dataChannel.state != RTCDataChannelState.RTCDataChannelClosed) {
        unawaited(dataChannel.close());
      }
    }
    if (peerConnection != null) {
      peerConnection.onConnectionState = null;
      peerConnection.onIceConnectionState = null;
      peerConnection.onIceGatheringState = null;
      peerConnection.onDataChannel = null;
      peerConnection.onIceCandidate = null;
      peerConnection.close();
    }
  }

  /// Forgets the peer and the incoming, outgoing and cancel state of the
  /// transfer the session was carrying.
  void _clearTransferContext(
    WebRTCTransferSession session, {
    required String reason,
  }) {
    _abandonInterruptedReceive(session, reason: reason);
    session.idleIncomingTimer?.cancel();
    session.idleIncomingTimer = null;
    session.lanOfferTriedTransferId = null;
    session.activeTransferSessionId = null;
    session.remoteDeviceId = null;
    session.remoteUserId = null;
    session.remoteDisplayName = null;
    session.lastReceivedOfferSdp = null;
    session.remoteSupportsCandidateBatching = false;
    session.remoteTransferFeatures = const <String>{};

    session.incomingTransferId = null;
    session.incomingFileName = null;
    session.incomingRelativePath = null;
    session.incomingSha256 = null;
    session.incomingTempPath = null;
    session.expectedSize = 0;
    session.receivedBytes = 0;
    session.fileSink = null;
    session.isCompressed = false;
    _resetIncomingStreamFeatures(session);
    session.webReceivedChunks.clear();

    session.outgoingTransferId = null;
    session.outgoingFileName = null;
    session.outgoingFileSize = 0;
    session.outgoingRelativePath = null;
    session.outgoingSourcePath = null;
    session.outgoingSha256 = null;

    session.cancelRequested = false;
    session.cancelActor = null;
    session.cancelReason = null;
    session.cancelTransferId = null;
  }

  /// Fails waiters, disposes crypto and digest state, releases flow control
  /// and clears buffers and queued candidates.
  ///
  /// The idle limit and the one LAN dial per transfer are not reset here: they
  /// last as long as the peer and transfer do (see [_clearTransferContext]),
  /// or repeating an offer would renew them.
  void _resetSessionRuntimeState(
    WebRTCTransferSession session, {
    required String reason,
  }) {
    session.bufferedIncomingRequest = null;
    session.awaitingAck = null;
    session.connectionGeneration += 1;
    session.pendingControlMessages = 0;
    session.pendingControlChars = 0;
    session.incomingAcceptInProgress = false;
    // Fail anyone still waiting, rather than leaving a sender on its 5-minute
    // acceptance timeout after the connection is gone.
    final acceptance = session.transferAcceptanceCompleter;
    session.transferAcceptanceCompleter = null;
    if (acceptance != null && !acceptance.isCompleted) {
      acceptance.completeError(StateError('Connection closed: $reason'));
      acceptance.future.ignore();
    }
    final handshake = session.cryptoHandshakeCompleter;
    session.cryptoHandshakeCompleter = null;
    if (handshake != null && !handshake.isCompleted) {
      handshake.completeError(StateError('Connection closed: $reason'));
      handshake.future.ignore();
    }
    session.pendingCryptoKeyPair = null;
    session.cryptoState?.cipherPool?.dispose();
    session.cryptoState = null;
    session.cryptoTransferId = null;
    session.outgoingChunkIndex = 0;
    session.incomingChunkIndex = 0;

    // Clean up flow control fields
    final flowCompleter = session.flowControlCompleter;
    session.flowControlCompleter = null;
    if (flowCompleter != null && !flowCompleter.isCompleted) {
      flowCompleter.complete();
    }
    session.isPausedByRemote = false;
    session.isSenderPaused = false;
    session.pendingWriteBytes = 0;

    session.endSignalPending = false;
    session.bufferedIncomingChunks.clear();
    session.decryptedWriteBuffer.clear();
    session.incomingDigest?.dispose();
    session.incomingDigest = null;
    session.dataChannelOpenListeners.clear();
    session.preGeneratedCryptoKeyPair = null;
    session.queuedCandidates.clear();
    session.preSessionCandidates.clear();
    session.pendingOfferTransferIds.clear();
    session.lastSelectedIcePairLogKey = null;
    session.allowPrivateHostCandidates = true;
    _clearSessionConnectionSnapshot(session);
  }

  void _releaseTransferSlot(String sessionId, {required String reason}) {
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

  /// Takes the device offline when the last transfer ends in the background.
  void _goOfflineIfIdleInBackground() {
    if (hasActiveTransfers) return;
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
