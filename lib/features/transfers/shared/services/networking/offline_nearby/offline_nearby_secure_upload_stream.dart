part of 'offline_nearby_service.dart';

/// Presence packets keep advertising wire version 2 because v2 apps drop any
/// other value. Streaming support is negotiated over /nearby/capabilities.
const _nearbyPresenceWireVersion = 2;
const _nearbyStreamProtocolVersion = 3;

typedef _EncryptedChunk = ({
  _OfflineNearbyEncryptedPayload payload,
  int plainSize,
  int start,
  List<int> plainBytes
});

class _OfflineNearbyPeerCapabilities {
  const _OfflineNearbyPeerCapabilities({
    this.deferredSha256 = false,
    this.streamUpload = false,
    this.codeCommit = false,
  });
  final bool deferredSha256;
  final bool streamUpload;

  /// Whether its verification codes use committed nonces from both sides.
  final bool codeCommit;
}

extension OfflineNearbyStreamUpload on OfflineNearbyService {
  Future<_OfflineNearbyPeerCapabilities> _fetchPeerCapabilities(
    OfflineNearbyPeer peer,
  ) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/capabilities'),
      );
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        return const _OfflineNearbyPeerCapabilities();
      }
      final data = jsonDecode(await utf8.decoder.bind(response).join()) as Map;
      final version = data['protocolVersion'];
      return _OfflineNearbyPeerCapabilities(
        deferredSha256: data['deferredSha256'] == true,
        streamUpload: version is int && version >= _nearbyStreamProtocolVersion,
        codeCommit: data['codeCommit'] == true,
      );
    } catch (_) {
      return const _OfflineNearbyPeerCapabilities();
    } finally {
      client.close(force: true);
    }
  }

  /// Resume query plus upload for one accepted file; v3 peers get one
  /// streamed request, older peers keep the per-chunk upload.
  Future<void> _transferAcceptedFile(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    _OfflineNearbyOutgoingFile desc,
    _OfflineNearbyPeerCapabilities capabilities,
  ) async {
    final nextChunkIndex =
        await _queryResumeChunkIndex(peer, session, desc.transferId);
    await _uploadToPeer(peer, session, desc, nextChunkIndex,
        deferredSha256: capabilities.deferredSha256,
        streaming: capabilities.streamUpload);
  }

  String _sha256Proof(
    _OfflineNearbySecureSession session,
    String transferId,
    String digest,
  ) =>
      base64UrlEncode(legacy_crypto.Hmac(legacy_crypto.sha256, session.authKey)
          .convert(utf8.encode('sha256:$transferId:$digest'))
          .bytes);

  Future<void> _streamFileToPeer(
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    _OfflineNearbyOutgoingFile desc,
    RandomAccessFile raf,
    int startChunk,
    int totalChunks, {
    required bool deferredSha256,
    required _NearbyDigestSink digestSink,
    required Sink<List<int>> hashInput,
  }) async {
    final totalBytes = desc.file.size;
    final transferId = desc.transferId;
    final client = HttpClient();
    var started = false;
    final generatorDone = Completer<void>();
    try {
      final request = await client.putUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/upload-stream', {
          'requestId': session.requestId,
          'transferId': transferId,
        }),
      );
      request.headers
        ..set(HttpHeaders.contentTypeHeader, 'application/octet-stream')
        ..set('x-zap-auth', _sessionToken(session))
        ..set('x-zap-chunk-index', startChunk.toString())
        ..set('x-zap-file-size', totalBytes.toString());
      request.contentLength = NearbyStreamFraming.bodyLength(
        fileSize: totalBytes,
        chunkSize: OfflineNearbyService._chunkSize,
        startChunk: startChunk,
        digestTrailer: deferredSha256,
      );
      final responseFuture = request.done;
      var answered = false; // the receiver replied before the body ended
      unawaited(responseFuture.then<void>((_) => answered = true,
          onError: (Object _) {}));

      Stream<Uint8List> frames() async* {
        started = true;
        Future<_EncryptedChunk>? pending =
            _readAndEncryptChunk(raf, session, desc, startChunk, totalBytes);
        try {
          for (var i = startChunk; i < totalChunks; i += 1) {
            if (_isNearbyTransferCancelled(transferId)) {
              throw _OfflineNearbyTransferCancelledException(
                  transferId: transferId,
                  actor: 'sender',
                  reason: 'user_cancelled');
            }
            if (answered) throw StateError('Receiver closed the upload');
            final current = await pending!;
            pending = null;
            if (deferredSha256) hashInput.add(current.plainBytes);
            if (i + 1 < totalChunks) {
              pending =
                  _readAndEncryptChunk(raf, session, desc, i + 1, totalBytes);
            }
            final box = current.payload;
            yield NearbyStreamFraming.encodeFrame(
                box.nonce, box.cipherText, box.mac);
            final sent =
                (current.start + current.plainSize).clamp(0, totalBytes);
            _updateTransfer(
              transferId,
              status: current.start > 0
                  ? 'Resuming nearby transfer…'
                  : 'Uploading…',
              progress: totalBytes <= 0 ? 0.0 : sent / totalBytes,
              transferredBytes: sent,
              totalBytes: totalBytes,
            );
          }
          if (deferredSha256) {
            hashInput.close();
            final digest = digestSink.value.toString();
            desc.sha256 = digest;
            yield Uint8List.fromList(utf8
                .encode(digest + _sha256Proof(session, transferId, digest)));
          }
        } finally {
          // The file handle is closed right after; let a prefetch finish.
          try {
            await pending;
          } on Object {
            // Surfaced through the stream error already.
          }
          generatorDone.complete();
        }
      }

      try {
        await request.addStream(frames());
      } catch (error) {
        if (error is _OfflineNearbyTransferCancelledException) rethrow;
        await _throwReceiverVerdict(responseFuture, peer, session, transferId);
        rethrow;
      }
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      _throwForUploadResponse(response.statusCode, body, transferId);
    } finally {
      client.close(force: true);
      // A failed socket cancels the stream asynchronously; the caller closes
      // the file next, so wait for any prefetch still reading it.
      if (started) {
        await generatorDone.future
            .timeout(const Duration(seconds: 5), onTimeout: () {});
      }
    }
  }

  void _throwForUploadResponse(int status, String body, String transferId) {
    if (status == HttpStatus.conflict && body.contains('cancelled')) {
      throw _OfflineNearbyTransferCancelledException(
          transferId: transferId, actor: 'receiver', reason: 'user_cancelled');
    }
    if (status != HttpStatus.ok) {
      throw StateError(body.isEmpty ? 'Nearby upload failed' : body);
    }
  }

  /// The receiver may answer (cancelled, rejected frame) and drop the
  /// connection while we are still writing; surface that answer instead of
  /// the socket error.
  Future<void> _throwReceiverVerdict(
    Future<HttpClientResponse> responseFuture,
    OfflineNearbyPeer peer,
    _OfflineNearbySecureSession session,
    String transferId,
  ) async {
    final String body;
    final int status;
    try {
      final response = await responseFuture.timeout(const Duration(seconds: 2));
      status = response.statusCode;
      body = await utf8.decoder.bind(response).join();
    } catch (_) {
      // Closing with unread upload bytes makes the receiver's TCP stack send a
      // reset, which can discard its answer before we read it. Ask again on a
      // fresh connection: the resume query reports a cancelled transfer, or
      // why the receiver rejected this upload (e.g. chunk-auth-failed).
      try {
        await _queryResumeChunkIndex(peer, session, transferId,
                surfaceLastError: true)
            .timeout(const Duration(seconds: 2));
      } on _OfflineNearbyTransferCancelledException {
        rethrow;
      } on StateError {
        rethrow;
      } catch (_) {
        // No verdict available; the caller surfaces the socket error.
      }
      return;
    }
    _throwForUploadResponse(status, body, transferId);
  }
}
