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
    final decoded = utf8.decode(payload.bytes!);
    NearbyNativePayloadMessage message;
    try {
      final raw = jsonDecode(decoded) as Map<String, dynamic>;
      message = NearbyNativePayloadMessage.fromMap(raw);
    } catch (_) {
      return;
    }
    final type = message.type;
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
        fileName: message.fileName ?? 'Incoming file',
        relativePath: message.relativePath,
        size: message.size ?? 0,
        sha256: message.sha256,
        senderUid: message.raw['senderUid'] as String?,
        senderDeviceId: message.raw['senderDeviceId'] as String?,
        endpointId: endpointId,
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
      } else if (update.status == PayloadStatus.FAILURE) {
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
    if (update.status == PayloadStatus.SUCCESS) {
      _incomingCompletedPayloads.add(update.id);
      unawaited(_tryFinalizeIncoming(update.id));
    }
  }

  Future<void> _tryFinalizeIncoming(int payloadId) async {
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
    if (accepted == null) {
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'failed',
        detail: AppCopy.text('ui48eddaf4'),
      );
      await _discardIncomingUri(uri);
      _incomingMetas.remove(payloadId);
      _incomingUris.remove(payloadId);
      _incomingCompletedPayloads.remove(payloadId);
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
    try {
      await Directory(p.dirname(resolved.finalPath)).create(recursive: true);
      await _nearby.copyFileAndDeleteOriginal(uri, resolved.finalPath);
      if (meta.sha256 != null && meta.sha256!.isNotEmpty) {
        final actual =
            await TransferChecksum.sha256ForFilePath(resolved.finalPath);
        if (actual != meta.sha256) {
          if (await File(resolved.finalPath).exists()) {
            await File(resolved.finalPath).delete();
          }
          throw StateError('Checksum verification failed after saving.');
        }
      }
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'completed',
        detail: AppCopy.text('ui5e6f1bf1'),
      );
      await _completeIncoming(meta, resolved.finalPath, status: 'completed');
      if (receivePrefs.autoOpenOnReceive) {
        await HistoryFileActionsService().openPath(resolved.finalPath);
      }
    } catch (error) {
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'failed',
        detail: error.toString(),
      );
      await _failIncoming(meta, error.toString());
      await _discardIncomingUri(uri);
    } finally {
      _incomingMetas.remove(payloadId);
      _incomingUris.remove(payloadId);
      _incomingCompletedPayloads.remove(payloadId);
    }
  }
}
