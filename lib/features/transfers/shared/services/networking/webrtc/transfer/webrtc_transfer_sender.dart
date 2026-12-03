part of '../webrtc_manager.dart';

extension WebRTCTransferSender on WebRTCManager {
  /// Sends one file over the session's data channel.
  ///
  /// [sha256] is a digest the caller already has; it goes in the metadata as
  /// it always has. Otherwise [computeSha256] says how to get one: a peer that
  /// reads trailer digests gets it in `end`, computed while the file is sent,
  /// so the first byte never waits for a hash; an older peer, or a web sender,
  /// waits for it up front as before. With neither, the file is unverified.
  ///
  /// Text-like files are gzip-streamed to peers that can inflate them, except
  /// on LAN links; see [webRtcShouldCompress]. The digest is always over the
  /// original bytes.
  Future<WebRTCTransferFinalization> sendData({
    required String name,
    required int size,
    required Stream<List<int>> Function(int offset) createStream,
    String? transferId,
    String? transferSessionId,
    String? relativePath,
    String? sha256,
    Future<String?> Function()? computeSha256,
    String? sourcePath,
    ShareContentKind contentKind = ShareContentKind.file,
  }) async {
    final prep = await _prepareOutgoingSession(
      name: name,
      size: size,
      transferId: transferId,
      transferSessionId: transferSessionId,
      relativePath: relativePath,
      sha256: sha256,
      sourcePath: sourcePath,
    );
    final session = prep.session;
    final channel = prep.channel;
    final effectiveTransferId = prep.effectiveTransferId;
    // The legacy `compressed` flag stays false: it declares the compressed
    // size up front, which a stream cannot know. Streamed gzip is negotiated.
    final streamCompress = !kIsWeb &&
        webRtcShouldCompress(
          fileName: name,
          size: size,
          profile: session.connectionProfile,
          route: session.activeConnectionRoute,
          peerSupportsGzipStream:
              session.remoteTransferFeatures.contains(webRtcFeatureGzipStream),
        );
    Zap.maybeFind<TransferHistoryMetadataService>()
        ?.stageContentKind(effectiveTransferId, contentKind);

    final integrity = await _resolveOutgoingIntegrity(
      session,
      sha256: sha256,
      computeSha256: computeSha256,
      transferId: transferId,
      transferSessionId: transferSessionId,
    );
    final metadataMessage = await _buildOutgoingMetadataMessage(
      session,
      contentKind: contentKind,
      transferId: effectiveTransferId,
      name: name,
      size: size,
      shouldCompress: false,
      relativePath: relativePath,
      sha256: integrity.metadataSha256,
      hashInEnd: integrity.hashInEnd,
      streamCompression: streamCompress ? webRtcStreamCompressionGzip : null,
    );
    channel.send(RTCDataChannelMessage(jsonEncode(metadataMessage)));
    Zap.log('Metadata sent, waiting for acceptance...');
    _logTransferState('metadata_sent', transferId: transferId, data: {
      'fileName': name,
      'fileSize': size,
      'compressed': streamCompress,
      'hashMode': integrity.mode.name,
    });

    final offset = await _waitForAcceptance(
      session,
      transferId: transferId,
      transferSessionId: transferSessionId,
      size: size,
    );
    final progress = _OutgoingProgress(
      this,
      channel: channel,
      size: size,
      offset: offset,
      transferId: transferId,
      progressId: transferId ?? transferSessionId,
      compressed: streamCompress,
    );

    final String? finalSha256;
    integrity.begin(offset);
    try {
      final source = _tapOutgoingSource(
        createStream(offset),
        size: size,
        integrity: integrity,
        progress: progress,
      );
      await _sendOutgoingPayload(
        session,
        channel: channel,
        // Level 1: a few times faster than the default for most of the gain
        // on text. Deflate runs on a worker so it never competes with the
        // send loop or the UI on this isolate.
        source: streamCompress ? gzipOnWorker(source, level: 1) : source,
        progress: progress,
        effectiveTransferId: effectiveTransferId,
        transferId: transferId,
        transferSessionId: transferSessionId,
      );
      // Started before the drain so the last of the hashing overlaps it.
      final digest = integrity.finish();
      while ((channel.bufferedAmount ?? 0) > 0) {
        if (transferSessionId != null) {
          _throwIfTransferCancelled(transferSessionId,
              transferId: transferId ?? transferSessionId);
        }
        await _waitForBufferedAmountBelow(
          channel,
          highWaterMark: 0,
          lowWaterMark: 0,
        );
      }
      progress.notify(force: true);
      finalSha256 = await digest;
    } finally {
      integrity.dispose();
      session.lanSend?.close();
      session.lanSend = null;
    }

    await channel.send(RTCDataChannelMessage(jsonEncode(
      await _buildOutgoingEndMessage(
        session,
        transferId: effectiveTransferId,
        hashInEnd: integrity.hashInEnd,
        sha256: finalSha256,
        wireBytes: streamCompress ? progress.wireSent : null,
      ),
    )));
    _logTransferState('send_end_sent', transferId: transferId, data: {
      'sentBytes': progress.sent,
      'fileSize': size,
      if (streamCompress) 'wireBytes': progress.wireSent,
      if (integrity.hashInEnd) 'trailerDigest': finalSha256 != null,
    });

    return _finalizeOutgoingTransfer(
      session,
      transferId: transferId,
      transferSessionId: transferSessionId,
      name: name,
      size: size,
      sourcePath: sourcePath,
      sha256: finalSha256,
      effectiveTransferId: effectiveTransferId,
      finalizationCompleter: prep.finalizationCompleter,
    );
  }
}
