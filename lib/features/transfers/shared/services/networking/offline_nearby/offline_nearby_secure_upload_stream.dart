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
    this.sealedDigest = false,
  });
  final bool deferredSha256;
  final bool streamUpload;

  /// Whether its verification codes use committed nonces from both sides.
  final bool codeCommit;

  /// Whether it can read an encrypted digest trailer.
  final bool sealedDigest;
}

extension OfflineNearbyStreamUpload on OfflineNearbyService {
  Future<_OfflineNearbyPeerCapabilities> _fetchPeerCapabilities(
    OfflineNearbyPeer peer,
  ) async {
    final client = HttpClient();
    // The reply text, or null when the peer refused.
    Future<String?> query() async {
      final request = await client.getUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/capabilities'),
      );
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) return null;
      return readNearbyReply(response);
    }

    try {
      // One deadline for the answer and its body together.
      final body =
          await query().timeout(OfflineNearbyService._capabilitiesTimeout);
      if (body == null) return const _OfflineNearbyPeerCapabilities();
      final data = jsonDecode(body) as Map;
      final version = data['protocolVersion'];
      return _OfflineNearbyPeerCapabilities(
        deferredSha256: data['deferredSha256'] == true,
        streamUpload: version is int && version >= _nearbyStreamProtocolVersion,
        codeCommit: data['codeCommit'] == true,
        sealedDigest: data['sealedDigest'] == true,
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
    session.peerOpensSealedDigest = capabilities.sealedDigest;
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
    final frameStream = _NearbyFrameStream(
      service: this,
      session: session,
      desc: desc,
      raf: raf,
      startChunk: startChunk,
      totalChunks: totalChunks,
      deferredSha256: deferredSha256,
      digestSink: digestSink,
      hashInput: hashInput,
    );
    try {
      final request = await client.putUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/upload-stream', {
          'requestId': session.requestId,
          'transferId': transferId,
        }),
      );
      request.headers
        ..set(HttpHeaders.contentTypeHeader, 'application/octet-stream')
        ..set('x-zap-file-size', totalBytes.toString());
      if (deferredSha256 && session.peerOpensSealedDigest) {
        request.headers.set('x-zap-digest', 'sealed');
      }
      _requestAuthHeaders(
        session,
        method: 'PUT',
        path: '/nearby/upload-stream',
        transferId: transferId,
        chunkIndex: startChunk,
      ).forEach(request.headers.set);
      request.contentLength = NearbyStreamFraming.bodyLength(
        fileSize: totalBytes,
        chunkSize: OfflineNearbyService._chunkSize,
        startChunk: startChunk,
        digestTrailer: deferredSha256,
      );
      final responseFuture = request.done;
      // The receiver may reply before the body ends.
      unawaited(responseFuture.then<void>((_) => frameStream.answered = true,
          onError: (Object _) {}));

      try {
        await request.addStream(frameStream.frames());
      } catch (error) {
        if (error is _OfflineNearbyTransferCancelledException) rethrow;
        await _throwReceiverVerdict(responseFuture, peer, session, transferId);
        rethrow;
      }
      final response = await request.close();
      final body = await readNearbyReply(response);
      _throwForUploadResponse(response.statusCode, body, transferId);
    } finally {
      client.close(force: true);
      // A failed socket cancels the stream asynchronously; the caller closes
      // the file next, so wait for any prefetch still reading it.
      if (frameStream.started) {
        await frameStream.generatorDone.future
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
      body = await readNearbyReply(response);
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

/// The framed upload body of one file: encrypts chunks one ahead of the
/// socket and feeds the digest. [answered] flips when the receiver replies
/// early, and [generatorDone] completes once no prefetch can still read the
/// file.
class _NearbyFrameStream {
  _NearbyFrameStream({
    required this.service,
    required this.session,
    required this.desc,
    required this.raf,
    required this.startChunk,
    required this.totalChunks,
    required this.deferredSha256,
    required this.digestSink,
    required this.hashInput,
  });

  final OfflineNearbyService service;
  final _OfflineNearbySecureSession session;
  final _OfflineNearbyOutgoingFile desc;
  final RandomAccessFile raf;
  final int startChunk;
  final int totalChunks;
  final bool deferredSha256;
  final _NearbyDigestSink digestSink;
  final Sink<List<int>> hashInput;

  bool started = false;
  bool answered = false;
  final Completer<void> generatorDone = Completer<void>();

  Stream<Uint8List> frames() async* {
    started = true;
    final totalBytes = desc.file.size;
    final transferId = desc.transferId;
    Future<_EncryptedChunk>? pending = service._readAndEncryptChunk(
        raf, session, desc, startChunk, totalBytes);
    try {
      for (var i = startChunk; i < totalChunks; i += 1) {
        if (service._isNearbyTransferCancelled(transferId)) {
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
          pending = service._readAndEncryptChunk(
              raf, session, desc, i + 1, totalBytes);
        }
        final box = current.payload;
        yield NearbyStreamFraming.encodeFrame(
            box.nonce, box.cipherText, box.mac);
        final sent = (current.start + current.plainSize).clamp(0, totalBytes);
        service._updateTransfer(
          transferId,
          status:
              current.start > 0 ? 'Resuming nearby transfer…' : 'Uploading…',
          progress: totalBytes <= 0 ? 0.0 : sent / totalBytes,
          transferredBytes: sent,
          totalBytes: totalBytes,
        );
      }
      if (deferredSha256) {
        hashInput.close();
        final digest = digestSink.value.toString();
        desc.sha256 = digest;
        yield session.peerOpensSealedDigest
            ? await service._sealDigestTrailer(session, transferId, digest)
            : Uint8List.fromList(utf8.encode(
                digest + service._sha256Proof(session, transferId, digest)));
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
}
