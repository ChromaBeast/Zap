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
  final entries = _buildDirectTransferEntries(controller,
      files: files,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      transferIds: transferIds);
  final entryIds =
      entries.map((entry) => entry.transferId).toList(growable: false);
  final remainingIds = entryIds.toSet();
  final nudgeFileName =
      entries.length == 1 ? entries.first.file.name : '${entries.length} files';
  final target = DirectTransferTarget(
      recipientUid: targetUid,
      recipientDeviceId: targetDeviceId,
      displayName: displayName,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint);
  final senderDeviceId = controller._deviceService.currentDeviceId;
  final reservationService =
      Get.isRegistered<TransferSessionReservationService>()
          ? Get.find<TransferSessionReservationService>()
          : null;

  void syncBatchMetadata() {
    for (var i = 0; i < entries.length; i += 1) {
      final index = controller._activeRemoteTransfers
          .indexWhere((item) => item.id == entries[i].transferId);
      if (index == -1) continue;
      controller._activeRemoteTransfers[index] =
          controller._activeRemoteTransfers[index].copyWith(
              targetLabel: displayName,
              batchIndex: i + 1,
              batchCount: entries.length);
    }
  }

  void updateRemaining(String status, {String? detail}) {
    for (final transferId in entryIds) {
      if (!remainingIds.contains(transferId)) continue;
      controller._updateTransfer(transferId, status: status, detail: detail);
      if (controller._transferSessionIds.containsKey(transferId)) {
        controller._setLiveCancelAction(transferId);
      }
    }
  }

  void trackRemainingEvent(String event, {Map<String, dynamic>? data}) {
    for (final transferId in entryIds) {
      if (!remainingIds.contains(transferId)) continue;
      controller._telemetry.event(transferId, event, data: data ?? const {});
    }
  }

  void failRemaining(
      {required Iterable<_DirectTransferBatchEntry> failedEntries,
      required String status,
      required String detail,
      required String telemetryEnd,
      String? toastTitle,
      String? toastDetail}) {
    _failDirectTransferEntries(controller, failedEntries,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
        status: status,
        detail: detail,
        telemetryEnd: telemetryEnd);
    if (toastTitle != null) {
      AppToast.error(toastTitle, detail: toastDetail ?? detail);
    }
  }

  syncBatchMetadata();
  for (final entry in entries) {
    await controller._progressService.createProgressNode(
      transferId: entry.transferId,
      recipientUid: targetUid,
      fileName: entry.file.name,
      fileSize: entry.file.size,
      routeKind: sameLocalNetworkHint == true
          ? TransferRouteKind.lan
          : TransferRouteKind.remote,
      connectionSubtype: sameLocalNetworkHint == true
          ? TransferConnectionSubtype.webrtcDirect
          : TransferConnectionSubtype.unknown,
    );
    controller._watchTransferRuntime(
      transferId: entry.transferId,
      senderUid: controller._authService.currentUser?.uid ?? '',
    );
  }
  final expectedSelfTransfer = _shouldSkipDirectTransferChecksum(controller,
      targetUid: targetUid, sameLocalNetwork: sameLocalNetworkHint == true);
  if (!expectedSelfTransfer && entries.isNotEmpty) {
    _primeDirectTransferChecksum(entries.first);
  }
  if (reservationService != null &&
      senderDeviceId != null &&
      senderDeviceId.isNotEmpty) {
    unawaited(() async {
      try {
        await reservationService.reserveSession(
          recipientUid: targetUid,
          recipientDeviceId: targetDeviceId,
          senderDeviceId: senderDeviceId,
        );
      } catch (error) {
        Get.log('RemoteShare: session reservation failed: $error');
      }
    }());
  }
  unawaited(controller._orchestration
      .sendDeviceNudgeIfNeeded(
    recipientUid: targetUid,
    recipientDeviceId: targetDeviceId,
    fileName: nudgeFileName,
    send: () => controller._sendSocialNudge(
      targetUid,
      targetDeviceId,
      nudgeFileName,
    ),
  )
      .then((sent) {
    if (!sent) return;
    for (final transferId in entryIds) {
      controller._telemetry.event(transferId, 'device_nudged', data: {
        'targetUid': targetUid,
        'targetDeviceId': targetDeviceId,
        'batchSize': entries.length,
      });
    }
  }));

  DirectTransferConnection? connection;
  var keepWarm = false;
  try {
    connection = await controller._directTransferService.connectToTarget(
      target: target,
      onStatus: (status, {detail}) => updateRemaining(status, detail: detail),
      onEvent: (event, {data}) {
        trackRemainingEvent(event, data: data);
        final sessionId = data?['sessionId'] as String?;
        if (event == 'session_created' &&
            sessionId != null &&
            sessionId.isNotEmpty) {
          for (final transferId in entryIds) {
            controller._transferSessionIds[transferId] = sessionId;
            controller._setLiveCancelAction(transferId);
            unawaited(controller._progressService.markConnecting(transferId));
          }
          final currentEntry = entries.firstWhereOrNull(
            (entry) => remainingIds.contains(entry.transferId),
          );
          if (currentEntry != null) {
            controller._webRTCManager.bindOutgoingTransferToSession(
              transferSessionId: sessionId,
              transferId: currentEntry.transferId,
              fileName: currentEntry.file.name,
              fileSize: currentEntry.file.size,
              sourcePath: currentEntry.file.path,
              relativePath: currentEntry.file.normalizedRelativePath,
            );
          }
        }
      },
    );
    for (final entry in entries) {
      await controller._progressService.markConnecting(
        entry.transferId,
        routeKind: connection.routeKind,
        connectionSubtype: connection.connectionSubtype,
        fallbackUsed: connection.fallbackUsed,
        fallbackChain: connection.fallbackChain,
        setupLatencyMs: connection.setupLatencyMs,
      );
    }
    for (var i = 0; i < entries.length; i += 1) {
      final entry = entries[i];
      final skipChecksum = _shouldSkipDirectTransferChecksum(controller,
          targetUid: targetUid, sameLocalNetwork: connection.sameLocalNetwork);
      if (!skipChecksum && i + 1 < entries.length) {
        _primeDirectTransferChecksum(entries[i + 1]);
      }
      controller._currentTransferId = entry.transferId;
      controller._updateTransfer(entry.transferId, status: 'Sending...');
      controller._setLiveCancelAction(entry.transferId);
      for (var j = i + 1; j < entries.length; j += 1) {
        controller._updateTransfer(entries[j].transferId,
            status: 'Queued in batch...',
            detail: 'Waiting for the active connection.');
        if (controller._transferSessionIds.containsKey(entries[j].transferId)) {
          controller._setLiveCancelAction(entries[j].transferId);
        }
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
                  'Selected web file data is unavailable. Please reselect the file.');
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
        final finalization = await controller._webRTCManager.sendData(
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
        if (finalization.isCompleted) {
          await controller._progressService.markDone(entry.transferId);
          controller._updateTransfer(
            entry.transferId,
            status: 'Completed',
            progress: 1.0,
            phase: TransferUiPhase.completed,
          );
          if (Get.isRegistered<NotificationService>()) {
            await Get.find<NotificationService>().completeTransferNotification(
              transferId: entry.transferId,
              fileName: entry.file.name,
              isDownload: false,
              detail: 'Recipient confirmed the file was saved.',
            );
          }
          controller._clearRemoteRecovery([entry.transferId]);
          controller._scheduleTransferCleanup(entry.transferId);
          controller._telemetry.end(entry.transferId, 'completed');
        } else {
          if (finalization.isSkipped) {
            await controller._progressService.markSkipped(
              entry.transferId,
              detail: finalization.detail,
            );
          } else {
            await controller._progressService.markFailed(
              entry.transferId,
              finalization.detail ?? 'Recipient could not save the file.',
            );
          }
          controller._updateTransfer(
            entry.transferId,
            status: finalization.isSkipped
                ? 'Skipped existing file'
                : 'Failed to save file',
            progress: 1.0,
            detail: finalization.detail,
            phase: finalization.isSkipped
                ? TransferUiPhase.completed
                : TransferUiPhase.failed,
          );
          controller._telemetry.end(
            entry.transferId,
            finalization.isSkipped ? 'skipped' : 'failed',
            data: {
              if (finalization.detail != null) 'detail': finalization.detail,
            },
          );
          if (Get.isRegistered<NotificationService>()) {
            if (finalization.isSkipped) {
              await Get.find<NotificationService>().skipTransferNotification(
                transferId: entry.transferId,
                fileName: entry.file.name,
                isDownload: false,
                detail: finalization.detail,
              );
            } else {
              await Get.find<NotificationService>().failTransferNotification(
                transferId: entry.transferId,
                fileName: entry.file.name,
                isDownload: false,
                status: 'Recipient could not save the file',
                detail: finalization.detail,
              );
            }
          }
          controller._scheduleTransferCleanup(entry.transferId);
        }
        if (controller._currentTransferId == entry.transferId) {
          controller._currentTransferId = null;
        }
      } on WebRTCTransferCancelledException catch (e) {
        final finalization = e.finalization;
        for (final cancelled in entries.skip(i)) {
          remainingIds.remove(cancelled.transferId);
          await controller._progressService.markCancelled(
            cancelled.transferId,
            actor: finalization.actor ?? 'sender',
          );
          controller._handleTransferFinalized(
            WebRTCTransferFinalization(
              transferId: cancelled.transferId,
              status: 'cancelled',
              detail: cancelled.transferId == entry.transferId
                  ? finalization.detail
                  : 'Batch cancelled by the user.',
              actor: finalization.actor,
              reason: finalization.reason,
            ),
          );
        }
        return;
      } catch (e) {
        for (final failed in entries.skip(i)) {
          await controller._progressService.markFailed(
            failed.transferId,
            e.toString(),
          );
        }
        failRemaining(
          failedEntries: entries.skip(i),
          status: 'Failed (send)',
          detail: e.toString(),
          telemetryEnd: 'failed',
          toastTitle: 'Transfer failed',
        );
        return;
      }
    }
    keepWarm = true;
    await controller._directTransferService
        .retainConnection(target: target, connection: connection);
  } on WebRTCTransferCancelledException catch (e) {
    for (final entry
        in entries.where((item) => remainingIds.contains(item.transferId))) {
      remainingIds.remove(entry.transferId);
      await controller._progressService.markCancelled(
        entry.transferId,
        actor: e.finalization.actor ?? 'sender',
      );
      controller._handleTransferFinalized(
        WebRTCTransferFinalization(
          transferId: entry.transferId,
          status: 'cancelled',
          detail: e.finalization.detail,
          actor: e.finalization.actor,
          reason: e.finalization.reason,
        ),
      );
    }
  } on TimeoutException {
    for (final entry
        in entries.where((item) => remainingIds.contains(item.transferId))) {
      await controller._progressService.markFailed(
        entry.transferId,
        'Connection timed out. Please retry.',
      );
    }
    failRemaining(
        failedEntries:
            entries.where((item) => remainingIds.contains(item.transferId)),
        status: 'Failed (connect)',
        detail: 'Connection timed out. Please retry.',
        telemetryEnd: 'timeout',
        toastTitle: 'Connection timed out',
        toastDetail: 'Check your network and try again.');
  } on StateError catch (e) {
    for (final entry
        in entries.where((item) => remainingIds.contains(item.transferId))) {
      await controller._progressService.markFailed(
        entry.transferId,
        e.message,
      );
    }
    failRemaining(
        failedEntries:
            entries.where((item) => remainingIds.contains(item.transferId)),
        status: 'Failed (prepare)',
        detail: e.message,
        telemetryEnd: 'failed');
  } catch (e) {
    for (final entry
        in entries.where((item) => remainingIds.contains(item.transferId))) {
      await controller._progressService.markFailed(
        entry.transferId,
        e.toString(),
      );
    }
    failRemaining(
        failedEntries:
            entries.where((item) => remainingIds.contains(item.transferId)),
        status: 'Failed (send)',
        detail: e.toString(),
        telemetryEnd: 'failed',
        toastTitle: 'Transfer failed');
  } finally {
    if (connection != null && !keepWarm) {
      await controller._directTransferService.closeConnection(
          connection: connection, reason: 'direct_batch_finished');
    }
  }
}
