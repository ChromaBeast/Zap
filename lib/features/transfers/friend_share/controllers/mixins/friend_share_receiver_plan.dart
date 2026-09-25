part of '../friend_share_workflow.dart';

extension FriendShareReceiverPlan on FriendShareWorkflow {
  Future<bool> _ensureReceiverReadyForAccept({
    required String requestId,
    required String deviceId,
    required bool allowUiFeedback,
  }) async {
    final source = allowUiFeedback ? 'foreground' : 'notification_action';
    _telemetry.event(requestId, 'request_notification_seen', data: {
      'source': source,
    });

    final signalingReady = await _webRTCManager.waitForSignalingReady(
      deviceId: deviceId,
      timeout: allowUiFeedback
          ? const Duration(seconds: 2)
          : const Duration(milliseconds: 700),
    );
    if (signalingReady) {
      _telemetry.event(requestId, 'receiver_ready', data: {
        'source': source,
        'deviceId': deviceId,
      });
      return true;
    }

    _telemetry.event(requestId, 'notification_accept_deferred', data: {
      'source': source,
      'reason': 'signaling_not_ready',
      'deviceId': deviceId,
    });
    if (allowUiFeedback) {
      AppToast.info(
        'Device not ready',
        detail: 'Open Zap and try accepting again in a moment.',
      );
    }
    return false;
  }

  Future<void> _ensureReceivePlanForAcceptedRequest({
    required TransferRequest request,
    required List<TransferRequestFile> files,
  }) async {
    if (!Zap.isRegistered<ReceivePreferencesService>()) return;
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    if (receivePrefs.pendingPlan != null) return;
    final initialDirectory = await receivePrefs.initialDirectory();
    final effectiveFiles = files.isNotEmpty
        ? files
        : [
            TransferRequestFile(
              fileName: request.fileName ?? 'Incoming file',
              fileSize: request.fileSize ?? 0,
              senderTransferId: request.senderTransferId,
            ),
          ];
    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
        files: effectiveFiles
            .map(
              (file) => ReceiveFilePlan(
                fileName: file.fileName,
                size: file.fileSize,
                transferId: file.senderTransferId,
                relativePath: file.relativePath,
                sha256: file.sha256,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
