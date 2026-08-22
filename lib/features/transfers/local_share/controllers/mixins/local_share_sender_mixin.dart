part of '../local_share_workflow.dart';

mixin _LocalShareSenderMixin on _LocalShareStateMixin {
  Future<void> sendToDevice(PlatformFile file, DeviceModel device) async {
    final transferId = '${DateTime.now().millisecondsSinceEpoch}';
    _addTransfer(
      transferId,
      file.name,
      isDownload: false,
      targetLabel: device.name,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.preparing,
    );

    try {
      final myUid = _authService.currentUser?.uid;
      final myDeviceId = _deviceService.currentDeviceId;
      if (myUid == null || myDeviceId == null) {
        _update(transferId,
            status: 'Failed (prepare)',
            detail: 'Device not ready',
            phase: TransferUiPhase.failed);
        return;
      }

      // Pre-warm TURN credentials in parallel with the Firestore session write.
      // By the time startConnection runs, _refreshTurnConfiguration will be a
      // cache hit (~1ms) instead of a blocking Firebase Function call (200–800ms).
      _webRTCManager.prewarmTurnConfiguration();

      final allowPrivateHostCandidates =
          _deviceService.isLikelySameLocalNetwork(device);
      final sessionFuture = _sessionService.createSession(
        recipientUid: myUid,
        recipientDeviceId: device.id,
        senderDeviceId: myDeviceId,
      );
      unawaited(
        _nudgeSelf(
          device.id,
          file.name,
          senderDeviceId: myDeviceId,
        ),
      );
      final sessionId = await sessionFuture;
      _transferSessionIds[transferId] = sessionId;
      final fileSize = await file.length();
      _webRTCManager.bindOutgoingTransferToSession(
        transferSessionId: sessionId,
        transferId: transferId,
        fileName: file.name,
        fileSize: fileSize,
        sourcePath: file.path,
      );
      _setLiveCancelAction(transferId);

      _update(
        transferId,
        status: 'Connecting...',
        phase: TransferUiPhase.preparing,
      );
      _setLiveCancelAction(transferId);
      await _webRTCManager.waitForConnectionSlot(
        transferSessionId: sessionId,
        timeoutSeconds: 90,
      );
      await _webRTCManager.startConnection(
        device.id,
        targetUserId: myUid,
        transferSessionId: sessionId,
        forceRelay: false,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
      );
      await _webRTCManager.waitUntilConnected(
        timeoutSeconds: 30,
        transferSessionId: sessionId,
      );

      _update(
        transferId,
        status: 'Starting transfer...',
        phase: TransferUiPhase.waiting,
      );
      _setLiveCancelAction(transferId);
      if (Zap.isRegistered<NotificationService>()) {
        await Zap.find<NotificationService>().showTransferStartedNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
          status: 'Starting transfer...',
          detail: 'Preparing the selected device to receive automatically.',
          stage: TransferNotificationStage.waiting,
        );
      }

      final finalization = await _webRTCManager.sendData(
        transferId: transferId,
        transferSessionId: sessionId,
        name: file.name,
        size: fileSize,
        sourcePath: file.path,
        createStream: (offset) {
          if (kIsWeb) {
            return file.readAsByteStream();
          } else {
            return File(file.path!).openRead(offset);
          }
        },
      );
      if (finalization.isCompleted) {
        _update(
          transferId,
          status: 'Completed',
          progress: 1.0,
          etaRemaining: Duration.zero,
          phase: TransferUiPhase.completed,
        );
        if (Zap.isRegistered<NotificationService>()) {
          await Zap.find<NotificationService>().completeTransferNotification(
            transferId: transferId,
            fileName: file.name,
            isDownload: false,
            detail: 'Recipient device confirmed the file was saved.',
          );
        }
      } else {
        _update(
          transferId,
          status: finalization.isSkipped
              ? 'Skipped existing file'
              : 'Failed to save file',
          progress: 1.0,
          detail: finalization.detail,
          phase: finalization.isSkipped
              ? TransferUiPhase.completed
              : TransferUiPhase.failed,
        );
        if (Zap.isRegistered<NotificationService>()) {
          if (finalization.isSkipped) {
            await Zap.find<NotificationService>().skipTransferNotification(
              transferId: transferId,
              fileName: file.name,
              isDownload: false,
              detail: finalization.detail,
            );
          } else {
            await Zap.find<NotificationService>().failTransferNotification(
              transferId: transferId,
              fileName: file.name,
              isDownload: false,
              status: 'Recipient could not save the file',
              detail: finalization.detail,
            );
          }
        }
      }
    } on WebRTCTransferCancelledException catch (e) {
      _setActions(transferId);
      _update(
        transferId,
        status: 'Cancelled',
        detail: e.finalization.detail,
        phase: TransferUiPhase.cancelled,
      );
      if (Zap.isRegistered<NotificationService>()) {
        await Zap.find<NotificationService>().cancelledTransferNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
          detail: e.finalization.detail,
        );
      }
      _scheduleCleanup(transferId);
    } on TimeoutException {
      _update(transferId,
          status: 'Failed (connect)',
          detail: 'Connection timed out. Please retry.',
          phase: TransferUiPhase.failed);
      if (Zap.isRegistered<NotificationService>()) {
        await Zap.find<NotificationService>().failTransferNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
          status: 'Connection timed out',
          detail: 'The recipient device did not connect in time.',
        );
      }
      _scheduleCleanup(transferId);
      AppToast.error('Connection timed out',
          detail: 'Check your network and try again.');
    } catch (e) {
      _update(transferId,
          status: 'Failed (connect)',
          detail: e.toString().split('\n').first,
          phase: TransferUiPhase.failed);
      if (Zap.isRegistered<NotificationService>()) {
        await Zap.find<NotificationService>().failTransferNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
          status: 'Transfer failed',
          detail: e.toString().split('\n').first,
        );
      }
      Zap.log('LocalShare: sendToDevice failed: $e');
    }
  }

  Future<void> _nudgeSelf(
    String deviceId,
    String filename, {
    String? senderDeviceId,
    int? fileCount,
    int? totalSize,
  }) async {
    final lastNudge = _lastNudgeTimes[deviceId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _LocalShareStateMixin._nudgeDebounceSeconds) return;
    }
    try {
      final uid = _authService.currentUser?.uid;
      if (uid == null) return;
      await ensureCallableAuthReady(requireVerifiedEmail: true);
      await FirebaseFunctions.instance.httpsCallable('SocialNudge').call({
        'senderId': uid,
        if (senderDeviceId != null) 'senderDeviceId': senderDeviceId,
        'recipientUid': uid,
        'recipientDeviceId': deviceId,
        'filename': filename,
        if (fileCount != null) 'fileCount': fileCount,
        if (totalSize != null) 'totalSize': totalSize,
      });
      _lastNudgeTimes[deviceId] = DateTime.now();
    } catch (e) {
      Zap.log('LocalShare: nudge failed (non-fatal): $e');
    }
  }
}
