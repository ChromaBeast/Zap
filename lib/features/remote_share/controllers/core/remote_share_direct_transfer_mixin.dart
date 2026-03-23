part of '../remote_share_controller.dart';

mixin _RemoteShareDirectTransferMixin
    on _RemoteShareStateMixin, _RemoteShareNudgeMixin {
  @override
  Future<void> _sendDirectFileToTarget({
    required ShareableFile file,
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
    String? transferId,
  }) async {
    final effectiveTransferId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = effectiveTransferId;

    final existingIndex = _activeRemoteTransfers
        .indexWhere((transfer) => transfer.id == effectiveTransferId);
    if (existingIndex == -1) {
      _addTransfer(
        ActiveTransfer(
          id: effectiveTransferId,
          fileName: file.name,
          status: 'Preparing...',
          progress: 0.0,
          isDownload: false,
        ),
      );
    } else {
      _updateTransfer(effectiveTransferId, status: 'Preparing...');
    }

    _telemetry.start(effectiveTransferId, type: telemetryType, context: {
      'targetUid': targetUid,
      'targetDeviceId': targetDeviceId,
      'targetDisplayName': displayName,
      'fileName': file.name,
      'fileSize': file.size,
      'preference': preference.name,
      if (sameLocalNetworkHint != null)
        'sameLocalNetworkHint': sameLocalNetworkHint,
    });

    try {
      await _sendSocialNudge(targetUid, targetDeviceId, file.name);
      _telemetry.event(effectiveTransferId, 'device_nudged', data: {
        'targetUid': targetUid,
        'targetDeviceId': targetDeviceId,
      });

      final connection = await _directTransferService.connectToTarget(
        target: DirectTransferTarget(
          recipientUid: targetUid,
          recipientDeviceId: targetDeviceId,
          displayName: displayName,
          preference: preference,
          sameLocalNetworkHint: sameLocalNetworkHint,
        ),
        onStatus: (status, {detail}) {
          _updateTransfer(
            effectiveTransferId,
            status: status,
            detail: detail,
          );
        },
        onEvent: (event, {data}) {
          _telemetry.event(
            effectiveTransferId,
            event,
            data: data ?? const {},
          );
        },
      );

      _updateTransfer(effectiveTransferId, status: 'Sending...');
      _telemetry.event(effectiveTransferId, 'send_started', data: {
        'fileName': file.name,
        'fileSize': file.size,
        'sessionId': connection.sessionId,
        'sameLocalNetwork': connection.sameLocalNetwork,
        'effectivePreference': connection.effectivePreference.name,
      });
      final checksumSha256 =
          await TransferChecksum.sha256ForShareableFile(file);

      await _webRTCManager.sendData(
        transferId: effectiveTransferId,
        transferSessionId: connection.sessionId,
        name: file.name,
        size: file.size,
        relativePath: file.normalizedRelativePath,
        sha256: checksumSha256,
        createStream: (offset) => kIsWeb
            ? file.file.readStream ?? Stream.value(file.file.bytes!.toList())
            : File(file.path!).openRead(offset),
      );
      _telemetry.end(effectiveTransferId, 'completed');
    } on TimeoutException {
      _updateTransfer(
        effectiveTransferId,
        status: 'Failed (connect)',
        detail: 'Connection timed out. Please retry.',
      );
      _scheduleTransferCleanup(effectiveTransferId);
      AppToast.error(
        'Connection timed out',
        detail: 'Check your network and try again.',
      );
      _telemetry.end(effectiveTransferId, 'timeout');
    } on StateError catch (e) {
      _updateTransfer(
        effectiveTransferId,
        status: 'Failed (prepare)',
        detail: e.message,
      );
      _scheduleTransferCleanup(effectiveTransferId);
      _telemetry.end(effectiveTransferId, 'failed', data: {
        'error': e.message,
      });
    } catch (e) {
      _updateTransfer(
        effectiveTransferId,
        status: 'Failed (send)',
        detail: e.toString(),
      );
      _scheduleTransferCleanup(effectiveTransferId);
      AppToast.error('Transfer failed', detail: e.toString());
      _telemetry.end(effectiveTransferId, 'failed', data: {
        'error': e.toString(),
      });
    }
  }
}
