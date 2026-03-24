part of '../remote_share_controller.dart';

class _DirectTransferBatchEntry {
  final ShareableFile file;
  final String transferId;
  String? checksumSha256;
  Future<String?>? checksumFuture;

  _DirectTransferBatchEntry({
    required this.file,
    required this.transferId,
  });
}

bool _shouldSkipDirectTransferChecksum(
  _RemoteShareStateMixin controller, {
  required String targetUid,
  required bool sameLocalNetwork,
}) {
  final myUid = controller._authService.currentUser?.uid;
  return sameLocalNetwork && myUid != null && myUid == targetUid;
}

void _primeDirectTransferChecksum(_DirectTransferBatchEntry entry) {
  entry.checksumFuture ??= TransferChecksum.sha256ForShareableFile(entry.file);
}

Future<String?> _resolveDirectTransferChecksum(
  _DirectTransferBatchEntry entry,
) async {
  final existing = entry.checksumSha256;
  if (existing != null && existing.isNotEmpty) {
    return existing;
  }
  final checksum =
      await (entry.checksumFuture ??= TransferChecksum.sha256ForShareableFile(
    entry.file,
  ));
  entry.checksumSha256 = checksum;
  return checksum;
}

void _scheduleDirectTransferRetry(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchEntry entry, {
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  required bool? sameLocalNetworkHint,
}) {
  controller._setTransferActions(
    entry.transferId,
    primaryLabel: 'Retry',
    primaryAction: () {
      controller._setTransferActions(entry.transferId);
      unawaited(controller._sendDirectFileToTarget(
        file: entry.file,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
        transferId: entry.transferId,
      ));
    },
    secondaryLabel: 'Dismiss',
    secondaryAction: () {
      controller._transferCleanupTimers.remove(entry.transferId)?.cancel();
      controller._activeRemoteTransfers.removeWhere(
        (transfer) => transfer.id == entry.transferId,
      );
    },
  );
}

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

  final useProvidedIds =
      transferIds != null && transferIds.length == files.length;
  final batchSeed = DateTime.now().microsecondsSinceEpoch;
  final entries = <_DirectTransferBatchEntry>[];

  for (var i = 0; i < files.length; i += 1) {
    final file = files[i];
    final providedTransferId = useProvidedIds ? transferIds[i] : null;
    final effectiveTransferId =
        providedTransferId != null && providedTransferId.isNotEmpty
            ? providedTransferId
            : files.length == 1
                ? DateTime.now().millisecondsSinceEpoch.toString()
                : '${batchSeed}_$i';

    controller._transferCleanupTimers[effectiveTransferId]?.cancel();
    controller._transferCleanupTimers.remove(effectiveTransferId);
    controller._setTransferActions(effectiveTransferId);
    controller._currentTransferId ??= effectiveTransferId;

    final existingIndex = controller._activeRemoteTransfers
        .indexWhere((transfer) => transfer.id == effectiveTransferId);
    if (existingIndex == -1) {
      controller._addTransfer(
        ActiveTransfer(
          id: effectiveTransferId,
          fileName: file.name,
          status: 'Preparing...',
          progress: 0.0,
          isDownload: false,
        ),
      );
    } else {
      controller._updateTransfer(effectiveTransferId, status: 'Preparing...');
    }

    controller._telemetry
        .start(effectiveTransferId, type: telemetryType, context: {
      'targetUid': targetUid,
      'targetDeviceId': targetDeviceId,
      'targetDisplayName': displayName,
      'fileName': file.name,
      'fileSize': file.size,
      'preference': preference.name,
      'batchSize': files.length,
      'batchIndex': i + 1,
      if (sameLocalNetworkHint != null)
        'sameLocalNetworkHint': sameLocalNetworkHint,
    });

    entries.add(
      _DirectTransferBatchEntry(
        file: file,
        transferId: effectiveTransferId,
      ),
    );
  }

  final remainingTransferIds = entries.map((entry) => entry.transferId).toSet();
  final nudgeFileName =
      entries.length == 1 ? entries.first.file.name : '${entries.length} files';
  final expectedLocalSelfTransfer = _shouldSkipDirectTransferChecksum(
    controller,
    targetUid: targetUid,
    sameLocalNetwork: sameLocalNetworkHint == true,
  );
  if (!expectedLocalSelfTransfer && entries.isNotEmpty) {
    _primeDirectTransferChecksum(entries.first);
  }

  unawaited(
    controller
        ._sendSocialNudge(targetUid, targetDeviceId, nudgeFileName)
        .then((_) {
      for (final entry in entries) {
        controller._telemetry.event(entry.transferId, 'device_nudged', data: {
          'targetUid': targetUid,
          'targetDeviceId': targetDeviceId,
          'batchSize': entries.length,
        });
      }
    }),
  );

  try {
    final connection = await controller._directTransferService.connectToTarget(
      target: DirectTransferTarget(
        recipientUid: targetUid,
        recipientDeviceId: targetDeviceId,
        displayName: displayName,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
      ),
      onStatus: (status, {detail}) {
        for (final transferId in remainingTransferIds) {
          controller._updateTransfer(
            transferId,
            status: status,
            detail: detail,
          );
        }
      },
      onEvent: (event, {data}) {
        for (final transferId in remainingTransferIds) {
          controller._telemetry.event(
            transferId,
            event,
            data: data ?? const {},
          );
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
        final checksumSha256 =
            skipChecksum ? null : await _resolveDirectTransferChecksum(entry);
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
          createStream: (offset) => kIsWeb
              ? entry.file.file.readStream ??
                  Stream.value(entry.file.file.bytes!.toList())
              : File(entry.file.path!).openRead(offset),
        );
        remainingTransferIds.remove(entry.transferId);
        controller._telemetry.end(entry.transferId, 'completed');
      } catch (e) {
        final failedEntries = entries.skip(i);
        for (final failedEntry in failedEntries) {
          controller._updateTransfer(
            failedEntry.transferId,
            status: 'Failed (send)',
            detail: e.toString(),
          );
          _scheduleDirectTransferRetry(
            controller,
            failedEntry,
            targetUid: targetUid,
            targetDeviceId: targetDeviceId,
            displayName: displayName,
            telemetryType: telemetryType,
            preference: preference,
            sameLocalNetworkHint: sameLocalNetworkHint,
          );
          controller._telemetry.end(failedEntry.transferId, 'failed', data: {
            'error': e.toString(),
          });
        }
        AppToast.error('Transfer failed', detail: e.toString());
        return;
      }
    }
  } on TimeoutException {
    for (final entry in entries) {
      if (!remainingTransferIds.contains(entry.transferId)) continue;
      controller._updateTransfer(
        entry.transferId,
        status: 'Failed (connect)',
        detail: 'Connection timed out. Please retry.',
      );
      _scheduleDirectTransferRetry(
        controller,
        entry,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
      );
      controller._telemetry.end(entry.transferId, 'timeout');
    }
    AppToast.error(
      'Connection timed out',
      detail: 'Check your network and try again.',
    );
  } on StateError catch (e) {
    for (final entry in entries) {
      if (!remainingTransferIds.contains(entry.transferId)) continue;
      controller._updateTransfer(
        entry.transferId,
        status: 'Failed (prepare)',
        detail: e.message,
      );
      _scheduleDirectTransferRetry(
        controller,
        entry,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
      );
      controller._telemetry.end(entry.transferId, 'failed', data: {
        'error': e.message,
      });
    }
  } catch (e) {
    for (final entry in entries) {
      if (!remainingTransferIds.contains(entry.transferId)) continue;
      controller._updateTransfer(
        entry.transferId,
        status: 'Failed (send)',
        detail: e.toString(),
      );
      _scheduleDirectTransferRetry(
        controller,
        entry,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
      );
      controller._telemetry.end(entry.transferId, 'failed', data: {
        'error': e.toString(),
      });
    }
    AppToast.error('Transfer failed', detail: e.toString());
  }
}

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
    await _sendDirectFilesToTargetBatch(
      this,
      files: [file],
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      transferIds: transferId == null ? null : [transferId],
    );
  }
}
