part of '../remote_share_controller.dart';

Future<void> _sendDirectFilesToTargetBatch(
  _RemoteShareStateMixin controller, {
  required List<ShareableFile> files,
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  bool? sameLocalNetworkHint,
  List<String>? transferIds,
}) async {
  if (files.isEmpty) return;
  final entries = _buildDirectTransferEntries(
    controller,
    files: files,
    targetUid: targetUid,
    targetDeviceId: targetDeviceId,
    displayName: displayName,
    telemetryType: telemetryType,
    preference: preference,
    sameLocalNetworkHint: sameLocalNetworkHint,
    transferIds: transferIds,
  );
  final entryIds =
      entries.map((entry) => entry.transferId).toList(growable: false);
  final remainingIds = entryIds.toSet();
  final nudgeFileName =
      entries.length == 1 ? entries.first.file.name : '${entries.length} files';
  final expectedSelfTransfer = _shouldSkipDirectTransferChecksum(
    controller,
    targetUid: targetUid,
    sameLocalNetwork: sameLocalNetworkHint == true,
  );
  if (!expectedSelfTransfer && entries.isNotEmpty) {
    _primeDirectTransferChecksum(entries.first);
  }
  unawaited(controller
      ._sendSocialNudge(targetUid, targetDeviceId, nudgeFileName)
      .then((_) {
    for (final transferId in entryIds) {
      controller._telemetry.event(transferId, 'device_nudged', data: {
        'targetUid': targetUid,
        'targetDeviceId': targetDeviceId,
        'batchSize': entries.length,
      });
    }
  }));
  final target = DirectTransferTarget(
    recipientUid: targetUid,
    recipientDeviceId: targetDeviceId,
    displayName: displayName,
    preference: preference,
    sameLocalNetworkHint: sameLocalNetworkHint,
  );
  DirectTransferConnection? connection;
  var keepWarm = false;
  try {
    connection = await controller._directTransferService.connectToTarget(
      target: target,
      onStatus: (status, {detail}) {
        for (final transferId in remainingIds) {
          controller._updateTransfer(transferId,
              status: status, detail: detail);
        }
      },
      onEvent: (event, {data}) {
        for (final transferId in remainingIds) {
          controller._telemetry
              .event(transferId, event, data: data ?? const {});
        }
      },
    );
    for (var i = 0; i < entries.length; i += 1) {
      final entry = entries[i];
      final skipChecksum = _shouldSkipDirectTransferChecksum(
        controller,
        targetUid: targetUid,
        sameLocalNetwork: connection.sameLocalNetwork,
      );
      if (!skipChecksum && i + 1 < entries.length) {
        _primeDirectTransferChecksum(entries[i + 1]);
      }
      controller._currentTransferId = entry.transferId;
      controller._updateTransfer(entry.transferId, status: 'Sending...');
      for (var j = i + 1; j < entries.length; j += 1) {
        controller._updateTransfer(
          entries[j].transferId,
          status: 'Queued in batch...',
          detail: 'Waiting for the active connection.',
        );
      }
      try {
        String? checksumSha256;
        if (!skipChecksum) {
          try {
            checksumSha256 = await _resolveDirectTransferChecksum(entry);
          } catch (e) {
            checksumSha256 = null;
            Get.log(
                'Direct transfer checksum failed for ${entry.file.name}: $e');
            controller._telemetry.event(entry.transferId, 'checksum_failed',
                data: {'error': e.toString()});
          }
        }

        Stream<List<int>> createStream(int offset) {
          if (kIsWeb) {
            final readStream = entry.file.file.readStream;
            if (readStream != null) return readStream;
            final bytes = entry.file.file.bytes;
            if (bytes == null) {
              throw StateError(
                'Selected web file data is unavailable. Please reselect the file.',
              );
            }
            return Stream.value(bytes.toList());
          }
          return File(entry.file.path!).openRead(offset);
        }

        controller._telemetry.event(entry.transferId, 'send_started', data: {
          'fileName': entry.file.name,
          'fileSize': entry.file.size,
          'sessionId': connection.sessionId,
          'sameLocalNetwork': connection.sameLocalNetwork,
          'effectivePreference': connection.effectivePreference.name,
          'connectionProfile': connection.connectionProfile.name,
          'batchSize': entries.length,
          'batchIndex': i + 1,
          'checksumEnabled': checksumSha256 != null,
        });
        await controller._webRTCManager.sendData(
          transferId: entry.transferId,
          transferSessionId: connection.sessionId,
          name: entry.file.name,
          size: entry.file.size,
          relativePath: entry.file.normalizedRelativePath,
          sha256: checksumSha256,
          sourcePath: entry.file.path,
          createStream: createStream,
        );
        remainingIds.remove(entry.transferId);
        controller._clearRemoteRecovery([entry.transferId]);
        controller._telemetry.end(entry.transferId, 'completed');
      } catch (e) {
        _failDirectTransferEntries(
          controller,
          entries.skip(i),
          targetUid: targetUid,
          targetDeviceId: targetDeviceId,
          displayName: displayName,
          telemetryType: telemetryType,
          preference: preference,
          sameLocalNetworkHint: sameLocalNetworkHint,
          status: 'Failed (send)',
          detail: e.toString(),
          telemetryEnd: 'failed',
        );
        AppToast.error('Transfer failed', detail: e.toString());
        return;
      }
    }
    keepWarm = true;
    await controller._directTransferService.retainConnection(
      target: target,
      connection: connection,
    );
  } on TimeoutException {
    _failDirectTransferEntries(
      controller,
      entries.where((item) => remainingIds.contains(item.transferId)),
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      status: 'Failed (connect)',
      detail: 'Connection timed out. Please retry.',
      telemetryEnd: 'timeout',
    );
    AppToast.error('Connection timed out',
        detail: 'Check your network and try again.');
  } on StateError catch (e) {
    _failDirectTransferEntries(
      controller,
      entries.where((item) => remainingIds.contains(item.transferId)),
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      status: 'Failed (prepare)',
      detail: e.message,
      telemetryEnd: 'failed',
    );
  } catch (e) {
    _failDirectTransferEntries(
      controller,
      entries.where((item) => remainingIds.contains(item.transferId)),
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      status: 'Failed (send)',
      detail: e.toString(),
      telemetryEnd: 'failed',
    );
    AppToast.error('Transfer failed', detail: e.toString());
  } finally {
    if (connection != null && !keepWarm) {
      await controller._directTransferService.closeConnection(
        connection: connection,
        reason: 'direct_batch_finished',
      );
    }
  }
}
