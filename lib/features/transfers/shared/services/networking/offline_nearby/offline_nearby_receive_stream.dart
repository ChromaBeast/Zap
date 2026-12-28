part of 'offline_nearby_service.dart';

/// Test-only switch that makes a v3 receiver behave like a v2 one.
final Expando<bool> _legacyReceiverMode = Expando<bool>();

extension OfflineNearbyReceiveStream on OfflineNearbyService {
  Map<String, dynamic> _capabilitiesJson() => {
        'deferredSha256': true,
        // Codes use a committed nonce from each side (see /nearby/reveal).
        'codeCommit': true,
        if (_legacyReceiverMode[this] != true) ...{
          'protocolVersion': OfflineNearbyService._protocolVersion,
          // Reads an encrypted digest trailer (`x-zap-digest: sealed`).
          'sealedDigest': true,
        },
      };

  bool _isReceiveCancelled(
    _OfflineNearbySecureSession session,
    String transferId,
  ) =>
      session.isTransferCancelled(transferId) ||
      _isNearbyTransferCancelled(transferId);

  /// Answers and closes the connection: the sender may still be mid-body.
  Future<void> _writeStreamJson(
    HttpRequest request,
    int statusCode,
    Map<String, dynamic> data,
  ) async {
    try {
      await _writeJson(request.response, statusCode, data);
    } on Object {
      // The sender already dropped the connection.
    }
  }

  /// v3: one PUT per file whose body is the encrypted chunk frames from the
  /// resume index on, decrypted and written as they arrive.
  Future<void> _handleIncomingUploadStream(HttpRequest request) async {
    if (_legacyReceiverMode[this] == true) {
      await _writeStreamJson(
          request, HttpStatus.notFound, {'ok': false, 'error': 'not-found'});
      return;
    }
    final requestId = request.uri.queryParameters['requestId'] ?? '';
    final transferId = request.uri.queryParameters['transferId'] ?? '';
    final session = await _verifiedSecureSession(request, requestId);
    if (session == null) return;
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    if (accepted == null || file == null) {
      await _writeStreamJson(request, HttpStatus.notFound,
          {'ok': false, 'error': 'transfer-not-accepted'});
      return;
    }
    if (_isReceiveCancelled(session, transferId)) {
      await _respondStreamCancelled(
          request, requestId, transferId, accepted, file);
      return;
    }
    final upload = await _openIncomingUpload(
        request, requestId, transferId, session, accepted, file);
    if (upload != null) await upload.run();
  }

  /// Checks that the PUT is the next expected chunk of the right length and
  /// opens the temp file for it; null when it was refused (and answered).
  Future<_IncomingUpload?> _openIncomingUpload(
    HttpRequest request,
    String requestId,
    String transferId,
    _OfflineNearbySecureSession session,
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
  ) async {
    final resolution = await _resolveReceiveResolution(accepted, file);
    final tempFile = File(resolution.tempPath);
    await tempFile.parent.create(recursive: true);
    final startChunk = await _nextChunkIndexForTemp(tempFile, file.fileSize);
    final requested =
        int.tryParse(request.headers.value('x-zap-chunk-index') ?? '') ?? -1;
    const chunkSize = OfflineNearbyService._chunkSize;
    final totalChunks =
        NearbyStreamFraming.totalChunks(file.fileSize, chunkSize);
    if (requested != startChunk || startChunk >= totalChunks) {
      await _writeStreamJson(request, HttpStatus.conflict,
          {'ok': false, 'error': 'unexpected-chunk'});
      return null;
    }
    final digestTrailer = file.deferredSha256;
    if (request.contentLength !=
        NearbyStreamFraming.bodyLength(
            fileSize: file.fileSize,
            chunkSize: chunkSize,
            startChunk: startChunk,
            digestTrailer: digestTrailer)) {
      await _writeStreamJson(request, HttpStatus.badRequest,
          {'ok': false, 'error': 'invalid-content-length'});
      return null;
    }

    final active = _activeReceiveFiles.remove(transferId);
    if (active != null) await active.close();
    // From chunk 0 nothing on disk is kept, so the digest covers the file.
    final raf = await tempFile.open(
        mode: startChunk == 0 ? FileMode.write : FileMode.append);
    _activeReceiveFiles[transferId] = raf;
    accepted.secureSession.lastStreamErrors.remove(transferId);
    // Hashed as written, so finalizing needs no second pass over the file. A
    // resumed file's prefix was written by an earlier request; it is verified
    // by re-reading the finished file instead.
    final digest =
        startChunk == 0 && (digestTrailer || resolution.expectedSha256 != null)
            ? OfflineNearbyReceiveDigest(
                failForTesting: _failStreamedDigest[this] == true)
            : null;
    return _IncomingUpload(
      this,
      request: request,
      requestId: requestId,
      transferId: transferId,
      session: session,
      accepted: accepted,
      file: file,
      resolution: resolution,
      startChunk: startChunk,
      totalChunks: totalChunks,
      raf: raf,
      digest: digest,
    );
  }

  Future<void> _respondStreamCancelled(
    HttpRequest request,
    String requestId,
    String transferId,
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file, [
    _OfflineNearbyReceiveResolution? resolution,
  ]) async {
    try {
      await _handleNearbyCancelledReceive(
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
        resolution:
            resolution ?? await _resolveReceiveResolution(accepted, file),
      );
    } on Object catch (error) {
      Zap.log('OfflineNearby: cancel cleanup failed (${error.runtimeType})');
    }
    await _writeStreamJson(
        request, HttpStatus.conflict, {'ok': false, 'error': 'cancelled'});
  }

  String _parseDigestTrailer(
    _OfflineNearbySecureSession session,
    String transferId,
    Uint8List frame,
  ) {
    final text = utf8.decode(frame, allowMalformed: true);
    final digest = text.substring(0, 64);
    final proof = text.substring(64);
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(digest) ||
        !_constantTimeEquals(
            proof, _sha256Proof(session, transferId, digest))) {
      throw const _OfflineNearbySecurityException('missing-integrity-proof');
    }
    return digest;
  }

  Future<void> _abortIncomingStream(
    HttpRequest request,
    String requestId,
    String transferId,
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
    _OfflineNearbyReceiveResolution resolution,
    Object error,
  ) async {
    final session = accepted.secureSession;
    final raf = _activeReceiveFiles.remove(transferId);
    try {
      await raf?.close();
    } on Object {
      // Already closed by a cancellation path.
    }
    if (error is _OfflineNearbyTransferCancelledException ||
        _isReceiveCancelled(session, transferId)) {
      await _respondStreamCancelled(
          request, requestId, transferId, accepted, file, resolution);
      return;
    }
    final (status, code) = switch (error) {
      _OfflineNearbySecurityException(:final errorCode) => (
          HttpStatus.forbidden,
          errorCode
        ),
      FormatException() => (HttpStatus.badRequest, 'invalid-stream'),
      _ => (HttpStatus.internalServerError, 'upload-failed'),
    };
    // Recorded first: the sender may already be asking via /nearby/resume.
    session.lastStreamErrors[transferId] = code;
    await _failIncomingUpload(transferId, accepted, file, error);
    await _writeStreamJson(request, status, {'ok': false, 'error': code});
  }
}

/// One v3 upload PUT: reads the encrypted frames off the request, decrypts
/// and writes each, then finishes or aborts the transfer.
class _IncomingUpload {
  _IncomingUpload(
    this._owner, {
    required this.request,
    required this.requestId,
    required this.transferId,
    required this.session,
    required this.accepted,
    required this.file,
    required this.resolution,
    required this.startChunk,
    required this.totalChunks,
    required this.raf,
    required this.digest,
  })  : dataFrames = totalChunks - startChunk,
        written = startChunk * OfflineNearbyService._chunkSize;

  final OfflineNearbyService _owner;
  final HttpRequest request;
  final String requestId;
  final String transferId;
  final _OfflineNearbySecureSession session;
  final _OfflineNearbyAcceptedRequest accepted;
  final _OfflineNearbyRequestFile file;
  final _OfflineNearbyReceiveResolution resolution;
  final int startChunk;
  final int totalChunks;
  final int dataFrames;
  final RandomAccessFile raf;
  final OfflineNearbyReceiveDigest? digest;
  int written;
  String? deferredDigest;
  // A failed frame is answered at once, then the rest of the body is read
  // and discarded: abandoning it would drop the connection before the
  // sender can read the answer.
  Object? failure;

  bool get _digestTrailer => file.deferredSha256;

  Future<void> run() async {
    const chunkSize = OfflineNearbyService._chunkSize;
    try {
      await readNearbyFrames(
        request,
        count: dataFrames + (_digestTrailer ? 1 : 0),
        lengthOf: (i) => i < dataFrames
            ? NearbyStreamFraming.frameLength(NearbyStreamFraming.plainSize(
                file.fileSize, startChunk + i, chunkSize))
            : NearbyStreamFraming.digestTrailerLength,
        onFrame: (i, frame) async {
          if (failure != null) return;
          try {
            await _handleFrame(i, frame);
          } on Object catch (error) {
            failure = error;
            await _abort(error);
          }
        },
      );
      if (failure != null) return;
      await _finish();
    } on Object catch (error) {
      if (failure != null) return; // already answered; sender hung up
      await _abort(error);
    } finally {
      digest?.dispose();
    }
  }

  Future<void> _finish() async {
    final finished = _owner._activeReceiveFiles.remove(transferId);
    if (finished != null) {
      await finished.flush();
      await finished.close();
    }
    final savedPath = await _owner._completeIncomingUpload(
      requestId,
      transferId,
      accepted,
      file,
      resolution.withDigests(
        expectedSha256: deferredDigest,
        streamedSha256: await digest?.finish(),
      ),
    );
    if (savedPath == null) {
      await _owner._writeStreamJson(
          request, HttpStatus.conflict, {'ok': false, 'error': 'cancelled'});
      return;
    }
    await _owner._writeStreamJson(request, HttpStatus.ok,
        {'ok': true, 'complete': true});
  }

  Future<void> _abort(Object error) => _owner._abortIncomingStream(
      request, requestId, transferId, accepted, file, resolution, error);

  void _throwIfCancelled() {
    if (_owner._isReceiveCancelled(session, transferId)) {
      throw _OfflineNearbyTransferCancelledException(
          transferId: transferId, actor: 'receiver', reason: 'user_cancelled');
    }
  }

  Future<void> _handleFrame(int i, Uint8List frame) async {
    const chunkSize = OfflineNearbyService._chunkSize;
    _throwIfCancelled();
    if (i >= dataFrames) {
      deferredDigest = request.headers.value('x-zap-digest') == 'sealed'
          ? await _owner._openDigestTrailer(session, transferId, frame)
          : _owner._parseDigestTrailer(session, transferId, frame);
      return;
    }
    final chunkIndex = startChunk + i;
    final plainSize =
        NearbyStreamFraming.plainSize(file.fileSize, chunkIndex, chunkSize);
    final parts = NearbyStreamFraming.decodeFrame(frame);
    final plain = await _owner._decryptChunk(
      session,
      transferId,
      chunkIndex,
      file.fileSize,
      plainSize,
      _OfflineNearbyEncryptedPayload(
        nonce: parts.nonce,
        cipherText: parts.cipherText,
        mac: parts.mac,
      ),
    );
    _throwIfCancelled();
    await raf.writeFrom(plain);
    await digest?.add(plain);
    written += plainSize;
    _owner._updateTransfer(
      transferId,
      status: startChunk > 0 ? 'Resuming…' : 'Receiving…',
      progress: file.fileSize <= 0 ? 0.0 : written / file.fileSize,
      transferredBytes: written,
      totalBytes: file.fileSize,
    );
  }
}
