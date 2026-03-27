part of '../friend_share_controller.dart';

extension FriendShareSenderConnection on FriendShareController {
  Future<void> _establishConnectionAndSend(
    String friendUid,
    String acceptedDeviceId,
    List<_BatchFileDescriptor> files, {
    String? friendName,
  }) async {
    final connection = await _directTransferService.connectToTarget(
      target: DirectTransferTarget(
        recipientUid: friendUid,
        recipientDeviceId: acceptedDeviceId,
        displayName: friendUid,
        preference: DirectTransferPreference.auto,
      ),
      onStatus: (status, {detail}) {
        for (final desc in files) {
          _update(desc.transferId, status: status, detail: detail);
        }
      },
      onEvent: (event, {data}) {
        _telemetry.event(files.first.transferId, event, data: data ?? const {});
      },
    );
    await _streamFilesOverConnection(
      files,
      friendUid,
      acceptedDeviceId,
      connection.sessionId,
      friendName: friendName,
    );
  }

  Future<void> _streamFilesOverConnection(
    List<_BatchFileDescriptor> files,
    String friendUid,
    String acceptedDeviceId,
    String sessionId, {
    String? friendName,
  }) async {
    for (final (_, desc) in files.indexed) {
      _update(desc.transferId, status: 'Sending...');
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().showTransferStartedNotification(
          transferId: desc.transferId,
          fileName: desc.file.name,
          isDownload: false,
        );
      }
      try {
        await _webRTCManager.sendData(
          transferId: desc.transferId,
          transferSessionId: sessionId,
          name: desc.file.name,
          size: desc.file.size,
          relativePath: desc.file.normalizedRelativePath,
          sha256: desc.checksumSha256,
          sourcePath: desc.file.path,
          createStream: (offset) {
            if (kIsWeb) {
              return desc.file.file.readStream ??
                  Stream.value(desc.file.file.bytes!.toList());
            }
            return File(desc.file.path!).openRead(offset);
          },
        );
        await _progressService.markDone(desc.transferId);
        _update(desc.transferId, status: 'Completed', progress: 1.0);
        if (Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>().completeTransferNotification(
            transferId: desc.transferId,
            fileName: desc.file.name,
            isDownload: false,
          );
        }
        _clearFriendRecovery([desc.transferId]);
        _scheduleCleanup(desc.transferId);
        _releaseTransferAdmissionFor(
          desc.transferId,
          reason: 'friend_send_completed',
        );
        _telemetry.end(desc.transferId, 'completed', data: {
          'targetDeviceId': acceptedDeviceId,
        });
      } catch (e) {
        _update(desc.transferId, status: 'Failed (send)', detail: e.toString());
        _updateFriendRecovery(
          [desc.transferId],
          status: 'Failed (send)',
          detail: e.toString(),
        );
        await _progressService.markCancelled(desc.transferId);
        if (Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>()
              .cancelTransferNotification(desc.transferId);
        }
        _scheduleCleanup(desc.transferId);
        _setRetryActions(
          [desc.transferId],
          onRetry: () => sendToFriend(
            desc.file,
            friendUid,
            friendName: friendName,
            transferId: desc.transferId,
          ),
        );
        _releaseTransferAdmissionFor(
          desc.transferId,
          reason: 'friend_send_failed',
        );
        _telemetry
            .end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
    }
  }
}
