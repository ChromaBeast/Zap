part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerDataMessages on WebRTCManager {
  void _handleDataChannelTextMessage(
    RTCDataChannelMessage message, {
    required WebRTCTransferSession session,
    required RTCDataChannel channel,
    required String? transferSessionId,
    required WebRTCTransferSession? Function() existingSession,
  }) {
    session.controlQueue = session.controlQueue.then((_) async {
      try {
        final decoded = jsonDecode(message.text);
        if (decoded is! Map) throw FormatException('Expected message object');
        final data = Map<String, dynamic>.from(decoded);
        final messageType = data['type']?.toString();
        final messageTransferId =
            data['id']?.toString() ?? data['transferId']?.toString();
        _logTransferState('data_channel_message_text',
            transferId: messageTransferId ?? transferSessionId,
            data: {'messageType': messageType});
        if (_sessionCancelMatches(session, transferId: messageTransferId) &&
            messageType != 'cancel') {
          _logTransferState('data_channel_message_ignored_cancelled',
              transferId: messageTransferId ?? transferSessionId,
              data: {'messageType': messageType});
          return;
        }
        if (messageType == 'crypto_init') {
          await _handleIncomingCryptoInit(session, data,
              transferSessionId: transferSessionId);
        } else if (messageType == 'crypto_ready') {
          await _handleIncomingCryptoReady(session, data);
        } else if (messageType == 'metadata') {
          final metadata = IncomingTransferMetadata.fromMap(data);
          await _handleIncomingMetadata(metadata,
              transferSessionId: transferSessionId);
        } else if (messageType == 'metadata_encrypted') {
          final metadata = IncomingTransferMetadata.fromMap(
            await _decryptIncomingMetadata(session, data),
          );
          await _handleIncomingMetadata(metadata,
              transferSessionId: transferSessionId);
        } else if (messageType == 'end') {
          session.endSignalPending = true;
          Zap.log('WebRTC: end received, checking if finalization is ready');
          _logTransferState('receive_end_pending',
              transferId: session.incomingTransferId ?? transferSessionId,
              data: {
                'receivedBytes': session.receivedBytes,
                'expectedBytes': session.expectedSize,
              });
          await _finalizeIncomingTransferIfReady(
              transferSessionId: transferSessionId);
        } else if (messageType == 'receive_finalized') {
          final finalization = WebRTCTransferFinalization.fromMap(data);
          _pendingTransferFinalizationAcks
              .remove(finalization.transferId)
              ?.complete(finalization);
          _logTransferState('receive_finalized_ack',
              transferId: finalization.transferId,
              data: {
                'status': finalization.status,
                if (finalization.detail != null) 'detail': finalization.detail,
                if (finalization.actor != null) 'actor': finalization.actor,
                if (finalization.reason != null) 'reason': finalization.reason,
              });
        } else if (messageType == 'accept') {
          session.transferAcceptanceCompleter?.complete(
            (data['offset'] as num?)?.toInt() ?? 0,
          );
        } else if (messageType == 'reject') {
          session.transferAcceptanceCompleter?.completeError('Rejected');
        } else if (messageType == 'cancel') {
          final actor = data['actor']?.toString() ?? 'remote';
          final reason = data['reason']?.toString() ?? 'user_cancelled';
          await cancelActiveTransfer(
            transferId: messageTransferId,
            transferSessionId: transferSessionId,
            actor: actor,
            reason: reason,
            notifyRemote: false,
          );
        } else if (messageType == 'p2p_progress') {
          final p2pTransferId = data['transferId']?.toString() ?? transferSessionId;
          final bytes = (data['bytes'] as num?)?.toInt() ?? 0;
          final total = (data['total'] as num?)?.toInt() ?? 0;
          if (p2pTransferId != null && total > 0) {
            final p = (bytes / total).clamp(0.0, 1.0);
            for (final listener in List.of(_progressListeners)) {
              listener(p2pTransferId, p);
            }
          }
        } else if (messageType == 'pause_transfer') {
          session.isPausedByRemote = true;
          session.flowControlCompleter ??= Completer<void>();
          Zap.log('FlowControl: Received pause_transfer from remote.');
        } else if (messageType == 'resume_transfer') {
          session.isPausedByRemote = false;
          final completer = session.flowControlCompleter;
          session.flowControlCompleter = null;
          if (completer != null && !completer.isCompleted) completer.complete();
          Zap.log('FlowControl: Received resume_transfer from remote.');
        }
      } catch (e) {
        Zap.log('Ignoring malformed data channel message: $e');
        _logTransferState('data_channel_message_malformed',
            transferId: transferSessionId, data: {'error': e.toString()});
      }
    }).catchError((e) {
      Zap.log('Error in controlQueue sequence: $e');
    });
  }

  void _handleDataChannelBinaryMessage(
    RTCDataChannelMessage message, {
    required WebRTCTransferSession session,
    required RTCDataChannel channel,
    required String? transferSessionId,
  }) {
    session.dataQueue = session.dataQueue.then((_) async {
      if (_sessionCancelMatches(session,
          transferId: session.incomingTransferId)) {
        _logTransferState('receive_chunk_ignored_cancelled',
            transferId: session.incomingTransferId ?? transferSessionId,
            data: {'chunkBytes': message.binary.length});
        return;
      }
      if (session.fileSink == null) {
        if (session.bufferedIncomingChunks.length >= 256) {
          Zap.log(
              'WebRTC: Pre-sink buffer cap (256 chunks) exceeded. Closing channel.');
          unawaited(cancelActiveTransfer(
            transferId: session.incomingTransferId,
            transferSessionId: transferSessionId,
            actor: 'receiver',
            reason: 'buffer_overflow',
          ));
          return;
        }
        session.bufferedIncomingChunks.add(message.binary);
        _logTransferState('receive_chunk_buffered_pre_metadata',
            transferId: session.incomingTransferId ?? transferSessionId,
            data: {
              'chunkBytes': message.binary.length,
              'bufferedCount': session.bufferedIncomingChunks.length,
            });
        return;
      }
      if (session.incomingTransferId != null &&
          session.expectedSize > 0 &&
          session.receivedBytes == 0) {
        session.incomingFirstByteAt ??= DateTime.now();
        _logTransferState('data_channel_first_binary_chunk',
            transferId: session.incomingTransferId,
            data: {
              'chunkBytes': message.binary.length,
              if (session.outgoingStartedAt != null &&
                  session.incomingFirstByteAt != null)
                'elapsedMs': session.incomingFirstByteAt!
                    .difference(session.outgoingStartedAt!)
                    .inMilliseconds,
            });
      }
      final chunkBytesCount = message.binary.length;
      session.pendingWriteBytes += chunkBytesCount;
      final tuning = _sendTuningForProfile(session.connectionProfile);
      final rxHighWaterMark = tuning.highWaterMark ~/ 2;
      final rxLowWaterMark = tuning.lowWaterMark ~/ 2;
      if (session.pendingWriteBytes > rxHighWaterMark &&
          !session.isSenderPaused) {
        session.isSenderPaused = true;
        channel.send(RTCDataChannelMessage(jsonEncode({
          'type': 'pause_transfer',
          'id': session.incomingTransferId,
        })));
        Zap.log(
          'FlowControl: Receiver buffer high (${session.pendingWriteBytes} bytes > $rxHighWaterMark). '
          'Sent pause_transfer for ${session.incomingTransferId}.',
        );
      }
      try {
        final decrypted =
            await _decodeIncomingBinaryChunk(session, message.binary);
        await _handleIncomingChunk(decrypted,
            transferSessionId: transferSessionId);
      } finally {
        session.pendingWriteBytes -= chunkBytesCount;
        if (session.pendingWriteBytes < 0) session.pendingWriteBytes = 0;
        if (session.isSenderPaused &&
            session.pendingWriteBytes <= rxLowWaterMark) {
          session.isSenderPaused = false;
          channel.send(RTCDataChannelMessage(jsonEncode({
            'type': 'resume_transfer',
            'id': session.incomingTransferId,
          })));
          Zap.log(
            'FlowControl: Receiver buffer low (${session.pendingWriteBytes} bytes <= $rxLowWaterMark). '
            'Sent resume_transfer for ${session.incomingTransferId}.',
          );
        }
      }
    }).catchError((e) {
      Zap.log('Error in dataQueue sequence: $e');
      final transferId = session.incomingTransferId;
      if (transferId != null) {
        unawaited(cancelActiveTransfer(
          transferId: transferId,
          transferSessionId: transferSessionId,
          actor: 'receiver',
          reason: 'write_error',
        ));
      }
    });
  }
}
