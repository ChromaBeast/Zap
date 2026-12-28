part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServicePayload on NearbyNativeTransportService {
  ReceivePreferencesService get _receivePrefs =>
      Zap.find<ReceivePreferencesService>();

  void _onPayloadReceived(String endpointId, Payload payload) {
    if (payload.type == PayloadType.FILE) {
      _onFilePayload(endpointId, payload);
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
    if (type == NearbyNativeProtocol.offer) {
      return _onOffer(endpointId, message);
    }
    if (type == NearbyNativeProtocol.offerAnswer) {
      return _onOfferAnswer(endpointId, message);
    }
    if (type == NearbyNativeProtocol.offerCancel) {
      return _onOfferCancel(endpointId, message);
    }
    if (type == 'file_meta') {
      return _onFileMeta(endpointId, message);
    }
    if (type == 'file_result') {
      final payloadId = (message['payloadId'] as num?)?.toInt();
      final outgoing = _outgoingTransfers[payloadId];
      if (outgoing == null || outgoing.endpointId != endpointId) return;
      _outgoingTransfers.remove(payloadId);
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

  /// Nearby has begun storing a file payload.
  void _onFilePayload(String endpointId, Payload payload) {
    final uri = payload.uri;
    if (uri == null || _incomingFiles.containsKey(payload.id)) return;
    final file = _IncomingNearbyFile(endpointId: endpointId, uri: uri);
    _incomingFiles[payload.id] = file;
    _noteFileActivity(endpointId);
    final meta = _incomingMetas[payload.id];
    if (_offers.refused.containsKey(payload.id) ||
        (meta != null && meta.endpointId != endpointId)) {
      unawaited(_dropPayload(payload.id, endpointId));
    } else if (meta == null) {
      _holdUnannounced(payload.id, file);
    } else {
      meta.fileTimer?.cancel();
      final early = meta.earlyUpdate;
      meta.earlyUpdate = null;
      if (early != null) _onIncomingUpdate(endpointId, early);
    }
  }

  void _onFileMeta(String endpointId, NearbyNativePayloadMessage message) {
    final payloadId = message.payloadId;
    if (payloadId == null ||
        _incomingMetas.containsKey(payloadId) ||
        _outgoingTransfers.containsKey(payloadId) ||
        _offers.refused.containsKey(payloadId)) {
      return;
    }
    final file = _incomingFiles[payloadId];
    if (file != null && file.endpointId != endpointId) return;
    final announced = _AnnouncedNearbyFile.tryParse({
      ...message.raw,
      'transferId': message.transferId ?? const Uuid().v4(),
      'size': message.size ?? 0,
    });
    final transferId =
        _localTransferId(endpointId, announced?.remoteId ?? '');
    // Two files under one id would share one line in the prompt.
    if (announced == null ||
        _incomingMetas.values.any((meta) => meta.transferId == transferId)) {
      unawaited(_dropPayload(payloadId, endpointId));
      return;
    }
    final meta = _IncomingNearbyMeta(
      payloadId: payloadId,
      transferId: transferId,
      announced: announced,
      sha256: message.sha256,
      senderLabel: _senderLabel(endpointId),
      endpointId: endpointId,
      contentKind: message.raw['contentKind'],
      deferredHash: message.hasDeferredHash,
    );
    _incomingMetas[payloadId] = meta;
    file?.metaTimer?.cancel();
    if (!_admitsSender(message.raw['senderUid'])) {
      unawaited(_refuseIncoming(meta));
      return;
    }
    if (file == null) _awaitPayload(meta);
    final approval = _takeApproval(meta);
    if (approval != null) {
      _markAccepted(meta, approval);
    } else {
      _queueForPrompt(meta);
    }
  }

  void _onPayloadTransferUpdate(
      String endpointId, PayloadTransferUpdate update) {
    _trackPayloadSpeed(update);
    final outgoing = _outgoingTransfers[update.id];
    if (outgoing != null) {
      if (outgoing.endpointId != endpointId) return;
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
      return;
    }
    _onIncomingUpdate(endpointId, update);
  }

  void _onIncomingUpdate(String endpointId, PayloadTransferUpdate update) {
    final meta = _incomingMetas[update.id];
    final file = _incomingFiles[update.id];
    // Control messages are payloads too; only files are tracked.
    if ((file?.endpointId ?? meta?.endpointId) != endpointId) return;
    if (_payloadEnded(update.status)) {
      unawaited(_abandonIncoming(
          update.id, 'The transfer was interrupted before it finished.'));
      return;
    }
    if (file == null) {
      // Replayed once the payload itself is known.
      meta?.earlyUpdate = update;
      return;
    }
    _noteFileActivity(endpointId);
    file.bytes = update.bytesTransferred;
    if (update.status == PayloadStatus.SUCCESS) file.completed = true;
    if (_offers.refused.containsKey(update.id)) {
      if (!file.completed) return;
      _offers.refused.remove(update.id);
      unawaited(_dropPayload(update.id, endpointId));
      return;
    }
    if (meta == null) {
      if (_heldBytes(endpointId, (meta) => meta == null) >
          _maxUnannouncedBytes) {
        unawaited(_dropPayload(update.id, endpointId));
      }
      return;
    }
    if (max(update.bytesTransferred, update.totalBytes) > meta.size) {
      unawaited(_refuseMidway(
          meta, 'The file is larger than the sender announced.'));
      return;
    }
    if (meta.accepted == null &&
        _heldBytes(endpointId,
                (meta) => meta != null && meta.accepted == null) >
            _maxUnacceptedBytes) {
      unawaited(_refuseMidway(meta, 'Too much arrived before it was accepted.'));
      return;
    }
    if (file.completed) {
      unawaited(_tryFinalizeIncoming(update.id));
    } else if (meta.accepted != null) {
      unawaited(_updateTransferProgress(
        transferId: meta.transferId,
        fileName: meta.fileName,
        isDownload: true,
        bytesDone: update.bytesTransferred,
        totalBytes: update.totalBytes,
      ));
    }
  }

  bool _payloadEnded(PayloadStatus status) =>
      status == PayloadStatus.FAILURE || status == PayloadStatus.CANCELED;

  /// Events for one payload arrive separately; only one may finalize it.
  Future<void> _tryFinalizeIncoming(int payloadId) async {
    if (_incomingMetas[payloadId]?.accepted == null ||
        _incomingFiles[payloadId]?.completed != true ||
        !_finalizingPayloads.add(payloadId)) {
      return;
    }
    try {
      await _finalizeIncoming(payloadId);
    } finally {
      _finalizingPayloads.remove(payloadId);
    }
  }

  Future<void> _finalizeIncoming(int payloadId) async {
    final meta = _incomingMetas[payloadId];
    final accepted = meta?.accepted;
    final uri = _incomingFiles[payloadId]?.uri;
    if (meta == null || accepted == null || uri == null) return;
    final receivePrefs = _receivePrefs;
    String? writePath;
    try {
      // The answer is only remembered as the next default. A pending plan
      // would outlive this transfer and steer an unrelated one.
      receivePrefs.remember(
        destinationDirectory: accepted.destinationDirectory,
        duplicatePolicy: accepted.duplicatePolicy,
      );
      final resolved = await _resolveIncomingPath(
        destinationDirectory: accepted.destinationDirectory,
        duplicatePolicy: accepted.duplicatePolicy,
        fileName: meta.fileName,
        relativePath: meta.relativePath,
      );
      if (resolved.skipped) {
        await _skipIncoming(meta, uri, resolved.finalPath);
        return;
      }

      await _showSavingIncoming(meta);
      // A file being replaced is written beside it, then swapped in once
      // verified.
      writePath = resolved.replacesExisting
          ? '${resolved.finalPath}.zap-part'
          : resolved.finalPath;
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

  Future<void> _skipIncoming(
      _IncomingNearbyMeta meta, String uri, String existingPath) async {
    await _discardIncomingUri(uri);
    _throwIfCancelled(meta);
    await _sendResult(
      meta.endpointId,
      meta.payloadId,
      status: 'skipped',
      detail: AppCopy.text('uif9663874'),
    );
    await _completeIncoming(meta, existingPath, status: 'skipped');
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
    _incomingMetas.remove(payloadId)?.fileTimer?.cancel();
    _incomingFiles.remove(payloadId);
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
    if (await File(writePath).length() != meta.size) {
      throw StateError('The file does not have the size the sender announced.');
    }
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
    required String? writePath,
  }) async {
    if (writePath != null && await File(writePath).exists()) {
      await File(writePath).delete();
    }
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
