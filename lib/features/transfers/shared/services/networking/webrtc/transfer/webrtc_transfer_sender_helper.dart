part of '../webrtc_manager.dart';

class _WebRTCOutgoingSessionPrep {
  final WebRTCTransferSession session;
  final RTCDataChannel channel;
  final Completer<WebRTCTransferFinalization>? finalizationCompleter;
  final String effectiveTransferId;

  const _WebRTCOutgoingSessionPrep({
    required this.session,
    required this.channel,
    this.finalizationCompleter,
    required this.effectiveTransferId,
  });
}

/// A chunk whose encryption has been dispatched to the cipher pool but whose
/// frame has not been handed to the data channel yet.
///
/// [plainLength] is captured at dispatch time because the frame carries the
/// encrypted length, and [recyclableBuffer] is the scratch buffer the plaintext
/// was read into — returned to the sender's free list once the frame is on the
/// channel, so a long transfer does not allocate a fresh chunk-sized buffer per
/// chunk.
class _PendingOutgoingChunk {
  _PendingOutgoingChunk({
    required this.frame,
    required this.plain,
    required this.plainLength,
    this.recyclableBuffer,
    this.lanIndex,
    this.counted = false,
  });

  Future<Uint8List> frame;
  final Uint8List plain;
  final int plainLength;
  final Uint8List? recyclableBuffer;

  /// Set while the frame is sealed for the LAN socket; null on the channel.
  int? lanIndex;

  /// Already counted in the progress totals, so a replay is not counted twice.
  final bool counted;
}

extension WebRTCTransferSenderHelper on WebRTCManager {
  Future<_WebRTCOutgoingSessionPrep> _prepareOutgoingSession({
    required String name,
    required int size,
    required String? transferId,
    required String? transferSessionId,
    required String? relativePath,
    required String? sha256,
    required String? sourcePath,
  }) async {
    if (size < 0) throw ArgumentError.value(size, 'size');
    if (transferSessionId != null) {
      bindOutgoingTransferToSession(
        transferSessionId: transferSessionId,
        transferId: transferId ?? transferSessionId,
        fileName: name,
        fileSize: size,
        sourcePath: sourcePath,
        relativePath: relativePath,
        sha256: sha256,
      );
      _throwIfTransferCancelled(
        transferSessionId,
        transferId: transferId ?? transferSessionId,
      );
    }
    final session = transferSessionId == null
        ? _session
        : _sessionStore.sessionFor(transferSessionId);
    if (session == null) {
      throw StateError(
          'Transfer session $transferSessionId is no longer active.');
    }
    final channel = session.dataChannel;
    if (channel == null ||
        channel.state != RTCDataChannelState.RTCDataChannelOpen) {
      _logTransferState('send_blocked_data_channel_closed',
          transferId: transferId,
          data: {
            'fileName': name,
            'fileSize': size,
          });
      throw Exception('Data channel not open. Wait for connection.');
    }
    final finalizationCompleter =
        transferId == null ? null : Completer<WebRTCTransferFinalization>();
    if (transferId != null) {
      _pendingTransferFinalizationAcks.remove(transferId);
      _pendingTransferFinalizationAcks[transferId] = finalizationCompleter!;
      session.awaitingAck = finalizationCompleter;
    }
    _logTransferState('send_started', transferId: transferId, data: {
      'fileName': name,
      'fileSize': size,
    });
    session.outgoingStartedAt = DateTime.now();
    session.outgoingFirstByteAt = null;
    final effectiveTransferId = transferId ?? transferSessionId ?? name;
    await _ensureOutgoingAppLayerCrypto(
      session,
      transferId: effectiveTransferId,
    );
    return _WebRTCOutgoingSessionPrep(
      session: session,
      channel: channel,
      finalizationCompleter: finalizationCompleter,
      effectiveTransferId: effectiveTransferId,
    );
  }

  Future<int> _waitForAcceptance(
    WebRTCTransferSession session, {
    required String? transferId,
    required String? transferSessionId,
    required int size,
  }) async {
    session.transferAcceptanceCompleter = Completer<int>();
    int offset = 0;
    try {
      offset = await session.transferAcceptanceCompleter!.future
          .timeout(const Duration(minutes: 5));
      if (transferSessionId != null) {
        _throwIfTransferCancelled(
          transferSessionId,
          transferId: transferId ?? transferSessionId,
        );
      }
    } catch (e) {
      session.transferAcceptanceCompleter = null;
      _logTransferState('send_acceptance_failed',
          transferId: transferId,
          data: {
            'error': e.toString(),
          });
      throw Exception('Transfer failed or timed out: $e');
    }
    session.transferAcceptanceCompleter = null;
    if (offset < 0 || offset > size) {
      throw StateError('Recipient requested an invalid resume offset.');
    }
    if (offset > 0 && transferId != null) {
      for (final listener in List.of(_senderResumeListeners)) {
        listener(transferId, offset, size);
      }
    }
    Zap.log('Transfer accepted (resuming from $offset), starting stream...');
    _logTransferState('send_accepted', transferId: transferId, data: {
      'offset': offset,
      'fileSize': size,
    });
    return offset;
  }

  Future<WebRTCTransferFinalization> _finalizeOutgoingTransfer(
    WebRTCTransferSession session, {
    required String? transferId,
    required String? transferSessionId,
    required String name,
    required int size,
    required String? sourcePath,
    required String? sha256,
    required String effectiveTransferId,
    required Completer<WebRTCTransferFinalization>? finalizationCompleter,
  }) async {
    if (finalizationCompleter == null) {
      final finalization = WebRTCTransferFinalization(
        transferId: transferId ?? transferSessionId ?? name,
        status: 'completed',
      );
      await _writeOutgoingTransferHistory(
        transferId: transferId,
        name: name,
        size: size,
        sourcePath: sourcePath,
        sha256: sha256,
        finalization: finalization,
      );
      _resetAppLayerCrypto(session, transferId: effectiveTransferId);
      return finalization;
    }
    late final WebRTCTransferFinalization finalization;
    try {
      finalization = await finalizationCompleter.future.timeout(
        Duration(minutes: 2 + (size / (1024 * 1024 * 1024)).ceil()),
        onTimeout: () => throw TimeoutException(
          'Timed out waiting for the recipient to finish saving the file.',
        ),
      );
      _logTransferState('send_finalized_ack_completed',
          transferId: transferId,
          data: {
            'status': finalization.status,
            if (finalization.detail != null) 'detail': finalization.detail,
            if (finalization.actor != null) 'actor': finalization.actor,
            if (finalization.reason != null) 'reason': finalization.reason,
          });
    } finally {
      final pending = _pendingTransferFinalizationAcks[transferId];
      if (identical(pending, finalizationCompleter)) {
        _pendingTransferFinalizationAcks.remove(transferId);
      }
      if (identical(session.awaitingAck, finalizationCompleter)) {
        session.awaitingAck = null;
      }
    }
    await _writeOutgoingTransferHistory(
      transferId: transferId,
      name: name,
      size: size,
      sourcePath: sourcePath,
      sha256: sha256,
      finalization: finalization,
    );
    unawaited(TransferPerformanceReportingService.reportTransfer(
      transferId: effectiveTransferId,
      manager: this,
      fileSizeBytes: size,
      durationMs: session.outgoingStartedAt == null
          ? null
          : DateTime.now()
              .difference(session.outgoingStartedAt!)
              .inMilliseconds,
      isSender: true,
    ));
    _resetAppLayerCrypto(session, transferId: effectiveTransferId);
    return finalization;
  }
}
