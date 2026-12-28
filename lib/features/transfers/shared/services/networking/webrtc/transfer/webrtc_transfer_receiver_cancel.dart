part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverCancel on WebRTCManager {
  String? _resolveTransferSessionId({
    String? transferId,
    String? transferSessionId,
  }) {
    if (transferSessionId != null && transferSessionId.isNotEmpty) {
      return transferSessionId;
    }
    if (transferId == null || transferId.isEmpty) {
      return null;
    }
    final direct = _sessionStore.sessionFor(transferId);
    if (direct != null) {
      return transferId;
    }
    for (final entry in _sessionStore.entries) {
      final session = entry.value;
      if (session.incomingTransferId == transferId ||
          session.outgoingTransferId == transferId ||
          session.cancelTransferId == transferId) {
        return entry.key;
      }
    }
    return null;
  }

  WebRTCTransferSession? _sessionForTransferOrSession({
    String? transferId,
    String? transferSessionId,
  }) {
    final resolvedSessionId = _resolveTransferSessionId(
      transferId: transferId,
      transferSessionId: transferSessionId,
    );
    if (resolvedSessionId == null) {
      return null;
    }
    return _sessionStore.sessionFor(resolvedSessionId);
  }

  bool _sessionCancelMatches(
    WebRTCTransferSession session, {
    String? transferId,
  }) {
    if (!session.cancelRequested) return false;
    if (transferId == null || transferId.isEmpty) return true;
    final cancelledId = session.cancelTransferId;
    return cancelledId == null || cancelledId == transferId;
  }

  WebRTCTransferFinalization _cancelFinalizationFor(
    WebRTCTransferSession session, {
    String? transferId,
    String? actor,
    String? reason,
  }) {
    final effectiveTransferId = transferId ??
        session.cancelTransferId ??
        session.outgoingTransferId ??
        session.incomingTransferId ??
        session.activeTransferSessionId ??
        'cancelled_transfer';
    final effectiveActor = actor ?? session.cancelActor;
    final effectiveReason = reason ?? session.cancelReason;
    final detail = effectiveActor == null
        ? 'Transfer cancelled.'
        : 'Cancelled by the $effectiveActor.';
    return WebRTCTransferFinalization(
      transferId: effectiveTransferId,
      status: 'cancelled',
      detail: detail,
      actor: effectiveActor,
      reason: effectiveReason,
    );
  }

  void _throwIfTransferCancelled(
    String transferSessionId, {
    String? transferId,
  }) {
    final session = _sessionStore.sessionFor(transferSessionId);
    if (session == null ||
        !_sessionCancelMatches(session, transferId: transferId)) {
      return;
    }
    throw WebRTCTransferCancelledException(
      _cancelFinalizationFor(session, transferId: transferId),
    );
  }

  Future<void> _cleanupCancelledIncomingTransfer(
    WebRTCTransferSession session,
  ) async {
    // Let a write already in flight finish before the file is closed under it.
    await _drainIncomingWrites(session);
    final sink = session.fileSink;
    session.fileSink = null;
    await _closeIncomingSink(sink);
    session.webReceivedChunks.clear();
    session.bufferedIncomingChunks.clear();
    session.decryptedWriteBuffer.clear();
    session.incomingDigest?.dispose();
    session.incomingDigest = null;
    session.endSignalPending = false;

    if (!kIsWeb) {
      final tempPath = session.incomingTempPath;
      if (tempPath != null && tempPath.isNotEmpty) {
        try {
          final tempFile = File(tempPath);
          if (await tempFile.exists()) await tempFile.delete();
        } catch (e) {
          // A locked file (Windows) must not turn a cancel into a crash.
          Zap.log('WebRTC: could not delete cancelled temp file: $e');
        }
      }
    }
    if (session.incomingTransferId != null &&
        Zap.isRegistered<ReceivePreferencesService>()) {
      Zap.find<ReceivePreferencesService>().completeTransfer(
        session.incomingTransferId,
      );
    }
  }

  Future<void> _recordCancelledTransferHistory(
    WebRTCTransferSession session,
    WebRTCTransferFinalization finalization,
  ) async {
    if (session.outgoingTransferId == finalization.transferId &&
        session.outgoingFileName != null &&
        session.outgoingFileSize > 0) {
      await _writeOutgoingTransferHistory(
        transferId: session.outgoingTransferId,
        name: session.outgoingFileName!,
        size: session.outgoingFileSize,
        sourcePath: session.outgoingSourcePath,
        sha256: session.outgoingSha256,
        finalization: finalization,
      );
      return;
    }

    if (session.incomingTransferId == finalization.transferId) {
      final receivePrefs = Zap.isRegistered<ReceivePreferencesService>()
          ? Zap.find<ReceivePreferencesService>()
          : ReceivePreferencesService();
      await _recordIncomingTransferHistory(
        receivePrefs: receivePrefs,
        savedPath: null,
        status: 'cancelled',
        checksumState: TransferVerificationState.none,
        session: session,
      );
    }
  }

  Future<void> _sendCancelToRemote(
    WebRTCTransferSession session,
    WebRTCTransferFinalization finalization, {
    required String sessionId,
    required String actor,
    required String reason,
  }) async {
    final channel = session.dataChannel;
    if (channel?.state != RTCDataChannelState.RTCDataChannelOpen) return;
    await channel!.send(
      RTCDataChannelMessage(
        jsonEncode({
          'type': 'cancel',
          'id': finalization.transferId,
          'actor': actor,
          'reason': reason,
        }),
      ),
    );
    _logTransferState(
      'transfer_cancel_sent',
      transferId: finalization.transferId,
      data: {
        'actor': actor,
        'reason': reason,
        'sessionId': sessionId,
      },
    );
  }

  /// Fails the sender's pending acceptance wait and completes a pending
  /// finalization ack with the cancellation.
  void _settleCancelWaiters(
    WebRTCTransferSession session,
    WebRTCTransferFinalization finalization,
  ) {
    final acceptanceCompleter = session.transferAcceptanceCompleter;
    session.transferAcceptanceCompleter = null;
    if (acceptanceCompleter != null && !acceptanceCompleter.isCompleted) {
      acceptanceCompleter.completeError(
        WebRTCTransferCancelledException(finalization),
      );
    }
    final waiter = _pendingTransferFinalizationAcks[finalization.transferId];
    // Another session may be sending under the same id; its wait goes on.
    final ownWait = session.awaitingAck;
    if (waiter == null || ownWait != null && !identical(waiter, ownWait)) {
      return;
    }
    _pendingTransferFinalizationAcks.remove(finalization.transferId);
    session.awaitingAck = null;
    if (!waiter.isCompleted) waiter.complete(finalization);
  }

  /// Which of [session]'s own transfers a peer's cancel is about. An id that
  /// belongs to another peer's transfer is replaced by this session's current
  /// one, so a peer can only ever cancel what it is sending or receiving.
  String? _ownedCancelId(WebRTCTransferSession session, String? transferId) {
    if (transferId == null ||
        transferId == session.incomingTransferId ||
        transferId == session.outgoingTransferId ||
        transferId == session.activeTransferSessionId ||
        _incomingApprovals.covers(
          senderUid: session.remoteUserId,
          transferId: transferId,
        )) {
      return transferId;
    }
    return session.outgoingTransferId ??
        session.incomingTransferId ??
        session.activeTransferSessionId;
  }

  /// Handles a peer's `cancel` message.
  Future<void> _handleRemoteCancel(
    WebRTCTransferSession session,
    Map<String, dynamic> data, {
    required String? messageTransferId,
    required String? transferSessionId,
  }) async {
    final transferId = _ownedCancelId(session, messageTransferId);
    if (transferId != null) {
      _incomingApprovals.revokeFromSender(transferId,
          senderUid: session.remoteUserId);
    }
    await cancelActiveTransfer(
      transferId: transferId,
      transferSessionId: transferSessionId,
      actor: data['actor']?.toString() ?? 'remote',
      reason: data['reason']?.toString() ?? 'user_cancelled',
      notifyRemote: false,
    );
  }

  /// Forgets that the user agreed to [transferId], so a sender that connects
  /// after the user cancelled is asked about again.
  void _withdrawIncomingConsent(String transferId) {
    _incomingApprovals.revokeTransfer(transferId);
    _registeredReceivePreferences()?.completeTransfer(transferId);
  }

  Future<WebRTCTransferFinalization?> cancelActiveTransfer({
    String? transferId,
    String? transferSessionId,
    required String actor,
    String reason = 'user_cancelled',
    bool notifyRemote = true,
  }) async {
    if (notifyRemote && transferId != null) {
      _withdrawIncomingConsent(transferId);
    }
    final sessionId = _resolveTransferSessionId(
      transferId: transferId,
      transferSessionId: transferSessionId,
    );
    final session = _sessionForTransferOrSession(
      transferId: transferId,
      transferSessionId: transferSessionId,
    );
    if (sessionId == null || session == null) {
      return null;
    }

    if (_sessionCancelMatches(session, transferId: transferId)) {
      return _cancelFinalizationFor(
        session,
        transferId: transferId,
        actor: actor,
        reason: reason,
      );
    }

    final finalization = _cancelFinalizationFor(
      session,
      transferId: transferId,
      actor: actor,
      reason: reason,
    );
    session.cancelRequested = true;
    session.cancelActor = actor;
    session.cancelReason = reason;
    session.cancelTransferId = finalization.transferId;
    _logTransferState(
      'transfer_cancel_requested',
      transferId: finalization.transferId,
      data: {
        'actor': actor,
        'reason': reason,
        'sessionId': sessionId,
      },
    );

    if (notifyRemote) {
      await _sendCancelToRemote(
        session,
        finalization,
        sessionId: sessionId,
        actor: actor,
        reason: reason,
      );
    }
    _settleCancelWaiters(session, finalization);

    await _cleanupCancelledIncomingTransfer(session);
    await _recordCancelledTransferHistory(session, finalization);

    for (final listener in List.of(_transferFinalizedListeners)) {
      listener(finalization);
    }

    _resetConnectionArtifacts(
      reason: 'transfer_cancelled_$actor',
      preserveTransferSlot: false,
      preserveSignalingContext: true,
      targetTransferSessionId: sessionId,
    );
    return finalization;
  }
}

extension WebRTCTransferCancelRoute on WebRTCManager {
  /// [TransferCancelRouter] entry: cancels [transferId] through
  /// [cancelActiveTransfer] when one of this manager's sessions carries it.
  Future<bool> _cancelRoutedTransfer(String transferId) async {
    _incomingApprovals.revokeTransfer(transferId);
    final session = _sessionForTransferOrSession(transferId: transferId);
    if (session == null) return false;
    final actor =
        session.incomingTransferId == transferId ? 'receiver' : 'sender';
    final finalization = await cancelActiveTransfer(
      transferId: transferId,
      actor: actor,
      reason: 'notification_cancelled',
    );
    return finalization != null;
  }
}
