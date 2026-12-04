part of '../webrtc_manager.dart';

/// The only streamed encoding this build produces or accepts.
const String webRtcStreamCompressionGzip = 'gzip';

/// Compressed bytes inflated at a time; at most about 4 MB of output.
const int _inflateSliceBytes = 4 * 1024;

/// Receive side of streamed compression (`streamCompression: gzip`).
///
/// Frames are inflated as they arrive, before anything else sees them, so the
/// write path, the byte counts, the size bound, resume offsets and the
/// incremental digest all work in original-file bytes exactly as for an
/// uncompressed transfer. Only the readiness check knows about wire bytes: the
/// gzip trailer can sit in a frame after the last byte of output, so
/// finalization also waits for the `wireBytes` that `end` reports.
extension WebRTCTransferReceiverInflate on WebRTCManager {
  /// Sets up the session for this file's encoding. Returns true when it was
  /// refused: an unknown encoding, or any on web, which has no zlib and never
  /// advertises `webRtcFeatureGzipStream`.
  bool _rejectUnsupportedStreamCompression(
    WebRTCTransferSession session,
    IncomingTransferMetadata metadata,
  ) {
    session.incomingInflater = null;
    session.incomingWireBytes = 0;
    session.expectedWireBytes = null;
    final encoding = metadata.streamCompression;
    if (encoding == null) return false;
    if (!kIsWeb && encoding == webRtcStreamCompressionGzip) {
      session.incomingInflater = WebRTCStreamInflater();
      return false;
    }
    _logTransferState('receive_rejected_stream_compression',
        transferId: session.incomingTransferId, data: {'encoding': encoding});
    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!
          .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
    return true;
  }

  Future<void> _handleIncomingChunk(Uint8List chunk,
      {String? transferSessionId, bool finalizeIfReady = true}) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    final inflater = session?.incomingInflater;
    if (session == null || inflater == null || session.fileSink == null) {
      return _storeIncomingChunk(chunk,
          transferSessionId: transferSessionId,
          finalizeIfReady: finalizeIfReady);
    }
    session.incomingWireBytes += chunk.length;
    // One frame can inflate a thousandfold. Feeding it in small slices and
    // writing each slice's output before the next keeps memory bounded.
    for (var start = 0; start < chunk.length; start += _inflateSliceBytes) {
      final end = start + _inflateSliceBytes < chunk.length
          ? start + _inflateSliceBytes
          : chunk.length;
      final pieces = inflater.add(
        Uint8List.sublistView(chunk, start, end),
        remainingBytes: session.expectedSize - session.receivedBytes,
      );
      for (final piece in pieces) {
        await _storeIncomingChunk(piece,
            transferSessionId: transferSessionId, finalizeIfReady: false);
      }
    }
    if (finalizeIfReady) {
      await _finalizeIncomingTransferIfReady(
          transferSessionId: transferSessionId);
    }
  }

  bool _incomingWireBytesComplete(WebRTCTransferSession session) {
    final expected = session.expectedWireBytes;
    return session.incomingInflater == null ||
        expected == null ||
        session.incomingWireBytes >= expected;
  }

  /// Ends the gzip stream. False when zlib reports it corrupt or it would
  /// inflate past the declared size: the file then fails verification. (A
  /// corrupt frame mid-stream throws from [WebRTCStreamInflater.add] instead,
  /// which cancels the receive with `write_error` like any write failure.)
  bool _closeIncomingInflater(WebRTCTransferSession session) {
    final inflater = session.incomingInflater;
    if (inflater == null) return true;
    session.incomingInflater = null;
    try {
      return inflater
          .close(remainingBytes: session.expectedSize - session.receivedBytes)
          .isEmpty;
    } catch (e) {
      Zap.log('WebRTC: compressed stream did not end cleanly: $e');
      return false;
    }
  }

  Future<void> _flushDecryptedBuffer(WebRTCTransferSession session) async {
    if (session.decryptedWriteBuffer.isEmpty) return;
    final chunk = session.decryptedWriteBuffer.takeBytes();
    final sink = session.fileSink;
    if (sink is RandomAccessFile) {
      await sink.writeFrom(chunk);
    } else if (sink is IOSink) {
      await sink.addStream(Stream.value(chunk));
    }
  }
}
