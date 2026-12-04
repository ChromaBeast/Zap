part of '../webrtc_manager.dart';

/// Ends a receive that the connection cut off, and guards the receive queue.
extension WebRTCTransferReceiverInterrupt on WebRTCManager {
  /// Waits for writes already queued for this session, so the file is never
  /// closed or deleted under a write still in flight.
  Future<void> _drainIncomingWrites(WebRTCTransferSession session) async {
    try {
      await session.dataQueue.timeout(const Duration(seconds: 10));
    } catch (e) {
      Zap.log('WebRTC: pending receive writes did not drain: $e');
    }
  }

  Future<void> _closeIncomingSink(Object? sink) async {
    if (kIsWeb) return;
    try {
      if (sink is RandomAccessFile) {
        await sink.flush();
        await sink.close();
      } else if (sink is IOSink) {
        await sink.flush();
        await sink.close();
      }
    } catch (e) {
      Zap.log('WebRTC: closing the receive file failed: $e');
    }
  }

  /// Takes an unfinished receive off [session] before the connection is torn
  /// down, then closes its file (keeping the `.part` for a resume), records
  /// it as failed and tells listeners, so nothing is left waiting on it.
  void _abandonInterruptedReceive(
    WebRTCTransferSession session, {
    required String reason,
  }) {
    final transferId = session.incomingTransferId;
    if (session.fileSink == null ||
        transferId == null ||
        session.cancelRequested) {
      return;
    }
    final snapshot = WebRTCTransferSession()
      ..incomingTransferId = transferId
      ..incomingFileName = session.incomingFileName
      ..expectedSize = session.expectedSize
      ..receivedBytes = session.receivedBytes
      ..remoteDisplayName = session.remoteDisplayName
      ..remoteDeviceId = session.remoteDeviceId
      ..activeConnectionRoute = session.activeConnectionRoute
      ..cancelReason = 'The connection was lost before the file finished.'
      ..fileSink = session.fileSink
      ..dataQueue = session.dataQueue;
    // Bytes already received but still batched for the next disk write.
    snapshot.decryptedWriteBuffer.add(session.decryptedWriteBuffer.takeBytes());
    session.fileSink = null;
    _logTransferState('receive_interrupted', transferId: transferId, data: {
      'reason': reason,
      'receivedBytes': session.receivedBytes,
      'expectedSize': session.expectedSize,
    });
    unawaited(_finishInterruptedReceive(snapshot, reason: reason));
  }

  Future<void> _finishInterruptedReceive(
    WebRTCTransferSession snapshot, {
    required String reason,
  }) async {
    await _drainIncomingWrites(snapshot);
    try {
      await _flushDecryptedBuffer(snapshot);
    } catch (e) {
      Zap.log('WebRTC: could not save the received bytes: $e');
    }
    await _closeIncomingSink(snapshot.fileSink);
    snapshot.fileSink = null;
    final receivePrefs = _registeredReceivePreferences();
    receivePrefs?.completeTransfer(snapshot.incomingTransferId);
    await _recordIncomingTransferHistory(
      receivePrefs: receivePrefs ?? ReceivePreferencesService(),
      savedPath: null,
      status: 'failed',
      checksumState: TransferVerificationState.none,
      session: snapshot,
    );
    final finalization = WebRTCTransferFinalization(
      transferId: snapshot.incomingTransferId!,
      status: 'failed',
      detail: snapshot.cancelReason,
      actor: 'receiver',
      reason: reason,
    );
    for (final listener in List.of(_transferFinalizedListeners)) {
      listener(finalization);
    }
  }

  /// A sender that ignores pause requests could otherwise queue decrypt and
  /// write work without limit. Past a hard cap the receive is cancelled.
  bool _rejectReceiveOverrun(
    WebRTCTransferSession session, {
    required int frameBytes,
    required String? transferSessionId,
  }) {
    final hardCap = session.rxHighWaterMark * 4 > webRtcReceiveHardCapBytes
        ? session.rxHighWaterMark * 4
        : webRtcReceiveHardCapBytes;
    if (session.pendingWriteBytes <= hardCap) return false;
    session.pendingWriteBytes -= frameBytes;
    _logTransferState('receive_overrun',
        transferId: session.incomingTransferId,
        data: {'pendingWriteBytes': session.pendingWriteBytes});
    unawaited(cancelActiveTransfer(
      transferId: session.incomingTransferId,
      transferSessionId: transferSessionId,
      actor: 'receiver',
      reason: 'receiver_overrun',
    ));
    return true;
  }
}

/// Signal handling failures (a cancelled transfer, bad SDP, relay-only with no
/// relay) end that one session cleanly instead of leaving it half-built.
extension WebRTCSignalHandlerGuard on WebRTCManager {
  Future<void> _guardSignalHandler(
    String kind,
    String transferId,
    Future<void> Function() handle, {
    bool resetOnFailure = true,
  }) async {
    try {
      await handle();
    } catch (e) {
      _logTransferState('signaling_handler_failed',
          transferId: transferId, data: {'kind': kind, 'error': '$e'});
      if (!resetOnFailure || _sessionStore.sessionFor(transferId) == null) {
        return;
      }
      _resetConnectionArtifacts(
        reason: 'signaling_${kind}_failed',
        targetTransferSessionId: transferId,
      );
    }
  }
}

/// Receive backlog above which a sender is treated as ignoring flow control.
const int webRtcReceiveHardCapBytes = 64 * 1024 * 1024;
