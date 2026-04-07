part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverControl on WebRTCManager {
  void bindOutgoingTransferToSession({
    required String transferSessionId,
    required String transferId,
    required String fileName,
    required int fileSize,
    String? sourcePath,
    String? relativePath,
    String? sha256,
  }) {
    final session = _resolveSessionForTransfer(transferSessionId, activate: true);
    session.outgoingTransferId = transferId;
    session.outgoingFileName = fileName;
    session.outgoingFileSize = fileSize;
    session.outgoingSourcePath = sourcePath;
    session.outgoingRelativePath = relativePath;
    session.outgoingSha256 = sha256;
    session.cancelRequested = false;
    session.cancelActor = null;
    session.cancelReason = null;
    session.cancelTransferId = null;
  }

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
    if (session == null || !_sessionCancelMatches(session, transferId: transferId)) {
      return;
    }
    throw WebRTCTransferCancelledException(
      _cancelFinalizationFor(session, transferId: transferId),
    );
  }

  Future<void> _cleanupCancelledIncomingTransfer(
    WebRTCTransferSession session,
  ) async {
    final sink = session.fileSink;
    session.fileSink = null;
    if (!kIsWeb && sink is IOSink) {
      try {
        await sink.flush();
      } catch (_) {}
      try {
        await sink.close();
      } catch (_) {}
    }
    session.webReceivedChunks.clear();
    session.bufferedIncomingChunks.clear();
    session.endSignalPending = false;

    if (!kIsWeb) {
      final tempPath = session.incomingTempPath;
      if (tempPath != null && tempPath.isNotEmpty) {
        final tempFile = File(tempPath);
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      }
    }
    if (session.incomingTransferId != null &&
        Get.isRegistered<ReceivePreferencesService>()) {
      Get.find<ReceivePreferencesService>().completeTransfer(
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
      final receivePrefs = Get.isRegistered<ReceivePreferencesService>()
          ? Get.find<ReceivePreferencesService>()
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

  Future<WebRTCTransferFinalization?> cancelActiveTransfer({
    String? transferId,
    String? transferSessionId,
    required String actor,
    String reason = 'user_cancelled',
    bool notifyRemote = true,
  }) async {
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

    final channel = session.dataChannel;
    if (notifyRemote &&
        channel?.state == RTCDataChannelState.RTCDataChannelOpen) {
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

    final acceptanceCompleter = session.transferAcceptanceCompleter;
    session.transferAcceptanceCompleter = null;
    if (acceptanceCompleter != null && !acceptanceCompleter.isCompleted) {
      acceptanceCompleter.completeError(
        WebRTCTransferCancelledException(finalization),
      );
    }
    final pendingFinalization =
        _pendingTransferFinalizationAcks.remove(finalization.transferId);
    if (pendingFinalization != null && !pendingFinalization.isCompleted) {
      pendingFinalization.complete(finalization);
    }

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

  void acceptIncomingTransfer({String? transferSessionId}) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null || session.incomingFileName == null) return;

    Get.log('Accepting transfer: ${session.incomingFileName}');
    _logTransferState('receive_accept_sent',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
          'resumeOffset': session.receivedBytes,
        });

    if (kIsWeb) {
      session.webReceivedChunks.clear();
      session.fileSink = true;
    } else {
      final resolution = await _resolveIncomingReceiveResolution(
        this,
        session: session,
      );
      final file = File(resolution.tempPath);
      await file.parent.create(recursive: true);
      session.incomingTempPath = resolution.tempPath;
      session.fileSink = file.openWrite(
          mode: session.receivedBytes > 0 ? FileMode.append : FileMode.write);
    }

    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!.send(RTCDataChannelMessage(jsonEncode({
        'type': 'accept',
        'offset': session.receivedBytes,
      })));
    }

    _flushBufferedIncomingChunks(transferSessionId: transferSessionId);
    unawaited(_finalizeIncomingTransferIfReady(
      transferSessionId: transferSessionId,
    ));
  }

  void rejectIncomingTransfer({String? transferSessionId}) {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null) return;
    Get.log('Rejecting transfer');
    _logTransferState('receive_reject_sent',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
        });
    session.incomingFileName = null;
    session.expectedSize = 0;
    session.fileSink = null;
    session.incomingTempPath = null;
    session.bufferedIncomingChunks.clear();

    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!
          .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
  }
}
