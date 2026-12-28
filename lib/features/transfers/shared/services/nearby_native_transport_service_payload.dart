part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServicePayload on NearbyNativeTransportService {
  void _onPayloadReceived(String endpointId, Payload payload) {
    if (payload.type == PayloadType.FILE) {
      if (payload.uri != null) {
        _incomingUris[payload.id] = payload.uri!;
      }
      unawaited(_tryFinalizeIncoming(payload.id));
      return;
    }
    if (payload.type != PayloadType.BYTES || payload.bytes == null) return;
    NearbyNativePayloadMessage message;
    try {
      // Any nearby endpoint can send bytes; malformed text is dropped here.
      final raw =
          jsonDecode(utf8.decode(payload.bytes!)) as Map<String, dynamic>;
      message = NearbyNativePayloadMessage.fromMap(raw);
    } catch (_) {
      return;
    }
    final type = message.type;
    if (type == NearbyNativeProtocol.hello) {
      return _onHello(endpointId, message);
    }
    if (type == NearbyNativeProtocol.fileDigest) {
      return _onFileDigest(endpointId, message);
    }
    if (type == 'file_meta') {
      if ((message.size ?? 0) <= 65536 && message.transferId != null) {
        TransportTransferSupport.stageContent(
            message.transferId!, message.raw['contentKind']);
      }
      final payloadId = message.payloadId;
      if (payloadId == null) return;
      _incomingMetas[payloadId] = _IncomingNearbyMeta(
        payloadId: payloadId,
        transferId: message.transferId ?? const Uuid().v4(),
        fileName: TransferStringUtils.sanitizeFilename(
            message.fileName ?? 'Incoming file'),
        relativePath: message.relativePath,
        size: message.size ?? 0,
        sha256: message.sha256,
        senderUid: message.raw['senderUid'] as String?,
        senderDeviceId: message.raw['senderDeviceId'] as String?,
        endpointId: endpointId,
        deferredHash: message.hasDeferredHash,
      );
      unawaited(_tryFinalizeIncoming(payloadId));
      return;
    }
    if (type == 'file_result') {
      final payloadId = (message['payloadId'] as num?)?.toInt();
      if (payloadId == null) return;
      final outgoing = _outgoingTransfers.remove(payloadId);
      if (outgoing == null) return;
      final status = message['status'] as String? ?? 'failed';
      final detail = message['detail'] as String? ??
          (status == 'completed'
              ? 'Saved on recipient device.'
              : 'Nearby native transfer failed.');
      if (status == 'completed' || status == 'skipped') {
        unawaited(_completeOutgoing(
          outgoing,
          status: status,
          detail: detail,
        ));
      } else {
        unawaited(_failOutgoing(outgoing, detail));
      }
    }
  }

  void _onPayloadTransferUpdate(
      String endpointId, PayloadTransferUpdate update) {
    _trackPayloadSpeed(update);
    final outgoing = _outgoingTransfers[update.id];
    if (outgoing != null) {
      if (update.status == PayloadStatus.IN_PROGRESS) {
        unawaited(_updateTransferProgress(
          transferId: outgoing.transferId,
          fileName: outgoing.file.name,
          isDownload: false,
          bytesDone: update.bytesTransferred,
          totalBytes: update.totalBytes,
        ));
      } else if (_payloadEnded(update.status)) {
        _outgoingTransfers.remove(update.id);
        unawaited(_failOutgoing(outgoing, 'Nearby native transfer failed.'));
      }
    }

    final incoming = _incomingMetas[update.id];
    if (incoming != null && update.status == PayloadStatus.IN_PROGRESS) {
      unawaited(_updateTransferProgress(
        transferId: incoming.transferId,
        fileName: incoming.fileName,
        isDownload: true,
        bytesDone: update.bytesTransferred,
        totalBytes: update.totalBytes,
      ));
    }
    if (_payloadEnded(update.status) && outgoing == null) {
      unawaited(_abandonIncoming(
          update.id, 'The transfer was interrupted before it finished.'));
    }
    if (update.status == PayloadStatus.SUCCESS) {
      _incomingCompletedPayloads.add(update.id);
      unawaited(_tryFinalizeIncoming(update.id));
    }
  }

  bool _payloadEnded(PayloadStatus status) =>
      status == PayloadStatus.FAILURE || status == PayloadStatus.CANCELED;

  /// Drops everything held for an incoming payload that will never finish.
  Future<void> _abandonIncoming(int payloadId, String detail) async {
    _pendingAcceptOffers.remove(payloadId)?.markGone();
    final meta = _incomingMetas.remove(payloadId);
    final uri = _incomingUris.remove(payloadId);
    _incomingCompletedPayloads.remove(payloadId);
    _digest.digests.remove(payloadId);
    if (uri != null) await _discardIncomingUri(uri);
    if (meta != null) await _failIncoming(meta, detail);
  }

  /// Events for one payload arrive separately; only one may finalize it.
  Future<void> _tryFinalizeIncoming(int payloadId) async {
    if (!_finalizingPayloads.add(payloadId)) return;
    try {
      await _finalizeIncoming(payloadId);
    } finally {
      _finalizingPayloads.remove(payloadId);
    }
  }

  Future<void> _finalizeIncoming(int payloadId) async {
    final meta = _incomingMetas[payloadId];
    final uri = _incomingUris[payloadId];
    if (meta == null ||
        uri == null ||
        !_incomingCompletedPayloads.contains(payloadId)) {
      return;
    }
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    final accepted = await _acceptIncomingTransfer(
      meta,
      receivePrefs: receivePrefs,
    );
    // Abandoned or cancelled while the dialog was open. Abandoning already
    // discarded the payload; a cancel did not, so release it here.
    if (!identical(_incomingMetas[payloadId], meta)) {
      await _discardIncomingUri(uri);
      _incomingUris.remove(payloadId);
      _incomingCompletedPayloads.remove(payloadId);
      return;
    }
    if (accepted == null) {
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'failed',
        detail: AppCopy.text('ui48eddaf4'),
      );
      await _discardIncomingUri(uri);
      _forgetIncomingPayload(payloadId);
      return;
    }

    final resolved = await _resolveIncomingPath(
      destinationDirectory: accepted.destinationDirectory,
      duplicatePolicy: accepted.duplicatePolicy,
      fileName: meta.fileName,
      relativePath: meta.relativePath,
    );
    if (resolved.skipped) {
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'skipped',
        detail: AppCopy.text('uif9663874'),
      );
      await _discardIncomingUri(uri);
      await _completeIncoming(meta, resolved.finalPath, status: 'skipped');
      return;
    }

    await _showSavingIncoming(meta);
    // A file being replaced is written beside it, then swapped in once verified.
    final writePath = resolved.replacesExisting
        ? '${resolved.finalPath}.zap-part'
        : resolved.finalPath;
    try {
      await _saveVerifiedPayload(
        meta,
        payloadId,
        uri,
        resolved,
        writePath: writePath,
        receivePrefs: receivePrefs,
      );
    } catch (error) {
      await _failIncomingPayload(meta, payloadId, uri, error,
          writePath: writePath);
    } finally {
      _forgetIncomingPayload(payloadId);
    }
  }

  Future<void> _showSavingIncoming(_IncomingNearbyMeta meta) async {
    _putTransfer(ActiveTransfer(
      routeLabel: 'Nearby',
      id: meta.transferId,
      fileName: meta.fileName,
      status: 'Receiving nearby transfer…',
      progress: 0.99,
      isDownload: true,
      phase: TransferUiPhase.transferring,
      detail: AppCopy.text('ui9dadb872'),
    ));
    await _notifyStart(
      transferId: meta.transferId,
      fileName: meta.fileName,
      isDownload: true,
      detail: AppCopy.text('ui9dadb872'),
    );
  }

  void _forgetIncomingPayload(int payloadId) {
    _incomingMetas.remove(payloadId);
    _incomingUris.remove(payloadId);
    _incomingCompletedPayloads.remove(payloadId);
    _digest.digests.remove(payloadId);
  }

  Future<void> _saveVerifiedPayload(
    _IncomingNearbyMeta meta,
    int payloadId,
    String uri,
    _ResolvedIncomingPath resolved, {
    required String writePath,
    required ReceivePreferencesService receivePrefs,
  }) async {
    await Directory(p.dirname(resolved.finalPath)).create(recursive: true);
    // Don't copy a payload whose transfer was cancelled meanwhile.
    _throwIfCancelled(meta);
    // One pass copies and hashes; the source URI is gone afterwards.
    final actual = await _fileCopier.copyAndHash(uri, writePath);
    final expected = await _expectedDigest(meta);
    if (expected != null && expected.isNotEmpty && actual != expected) {
      throw StateError('Checksum verification failed after saving.');
    }
    _throwIfCancelled(meta);
    if (resolved.replacesExisting) {
      await File(writePath).rename(resolved.finalPath);
    }
    await _sendResult(
      meta.endpointId,
      payloadId,
      status: 'completed',
      detail: AppCopy.text('ui5e6f1bf1'),
    );
    await _completeIncoming(meta, resolved.finalPath, status: 'completed');
    await HistoryFileActionsService().handleReceived(
      resolved.finalPath,
      autoOpen: receivePrefs.autoOpenOnReceive,
    );
  }

  Future<void> _failIncomingPayload(
    _IncomingNearbyMeta meta,
    int payloadId,
    String uri,
    Object error, {
    required String writePath,
  }) async {
    if (await File(writePath).exists()) await File(writePath).delete();
    // Any error after a cancel (not just the cancel check itself) belongs
    // to a transfer the cancel already released; don't mark it failed.
    final cancelled = error is _ReceiveCancelled ||
        !identical(_incomingMetas[payloadId], meta);
    final detail =
        cancelled ? const _ReceiveCancelled().toString() : error.toString();
    await _sendResult(
      meta.endpointId,
      payloadId,
      status: 'failed',
      detail: detail,
    );
    if (!cancelled) await _failIncoming(meta, detail);
    await _discardIncomingUri(uri);
  }
}
