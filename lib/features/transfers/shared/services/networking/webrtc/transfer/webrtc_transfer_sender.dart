part of '../webrtc_manager.dart';

extension WebRTCTransferSender on WebRTCManager {
  /// Sends one file over the session's data channel.
  ///
  /// [sha256] is a digest the caller already has; it goes in the metadata as
  /// it always has. Otherwise [computeSha256] says how to get one: a peer that
  /// reads trailer digests gets it in `end`, computed while the file is sent,
  /// so the first byte never waits for a hash; an older peer, or a web sender,
  /// waits for it up front as before. With neither, the file is unverified.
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
    const shouldCompress = false;
    final prep = await _prepareOutgoingSession(
      name: name,
      size: size,
      transferId: transferId,
      transferSessionId: transferSessionId,
      relativePath: relativePath,
      sha256: sha256,
      sourcePath: sourcePath,
      shouldCompress: shouldCompress,
    );
    final session = prep.session;
    final channel = prep.channel;
    final effectiveTransferId = prep.effectiveTransferId;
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
      shouldCompress: shouldCompress,
      relativePath: relativePath,
      sha256: integrity.metadataSha256,
      hashInEnd: integrity.hashInEnd,
    );
    channel.send(RTCDataChannelMessage(jsonEncode(metadataMessage)));
    Zap.log('Metadata sent, waiting for acceptance...');
    _logTransferState('metadata_sent', transferId: transferId, data: {
      'fileName': name,
      'fileSize': size,
      'compressed': shouldCompress,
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
    );

    final String? finalSha256;
    integrity.begin(offset);
    try {
      await _sendOutgoingPayload(
        session,
        channel: channel,
        source: _tapOutgoingSource(
          createStream(offset),
          size: size,
          integrity: integrity,
          progress: progress,
        ),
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
    }

    await channel.send(RTCDataChannelMessage(jsonEncode(
      await _buildOutgoingEndMessage(
        session,
        transferId: effectiveTransferId,
        hashInEnd: integrity.hashInEnd,
        sha256: finalSha256,
      ),
    )));
    _logTransferState('send_end_sent', transferId: transferId, data: {
      'sentBytes': progress.sent,
      'fileSize': size,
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
