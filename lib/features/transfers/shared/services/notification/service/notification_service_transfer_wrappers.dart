part of '../notification_service.dart';

/// Convenience wrappers around [showTransferNotification] for specific stages.
extension NotificationServiceTransferWrappers on NotificationService {
  Future<void> showTransferStartedNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String? status,
    String? detail,
    TransferNotificationStage? stage,
  }) async {
    // Cancel any pending file-request notification for this filename once,
    // when the transfer actually starts (not on every progress event).
    if (fileName.isNotEmpty) {
      await _cancelPendingRequestNotificationsForFile(this, fileName);
    }
    return showTransferNotification(
      title: fileName,
      body: status ??
          (isDownload ? AppCopy.text('ui2ac7a3f9') : AppCopy.text('uif74cf0e')),
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: stage ?? TransferNotificationStage.preparing,
      ongoing: true,
      indeterminate: true,
    );
  }

  Future<void> updateTransferProgressNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required double progress,
    String? status,
    String? detail,
    TransferNotificationStage? stage,
  }) {
    final direction = isDownload ? 'Receiving transfer' : 'Sending transfer';
    return showTransferNotification(
      title: fileName,
      body: status?.isNotEmpty == true ? status! : direction,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      progress: progress,
      detail: detail,
      stage: stage,
      ongoing: progress < 1.0,
    );
  }

  Future<void> completeTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String? status,
    String? detail,
  }) {
    FeedbackSounds.instance.play(SoundEvent.transferCompleted);
    return showTransferNotification(
      title: fileName,
      body: status ??
          (isDownload ? AppCopy.text('ui9ddc09b') : AppCopy.text('uib3eed218')),
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.completed,
      progress: 1.0,
      ongoing: false,
      showCompleteIcon: true,
    );
  }

  Future<void> failTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String status,
    String? detail,
  }) {
    FeedbackSounds.instance.play(SoundEvent.transferFailed);
    return showTransferNotification(
      title: fileName,
      body: status,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.failed,
      ongoing: false,
    );
  }

  Future<void> skipTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String status = 'Skipped existing file',
    String? detail,
  }) {
    return showTransferNotification(
      title: fileName,
      body: status,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.skipped,
      ongoing: false,
    );
  }

  Future<void> cancelledTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String status = 'Transfer cancelled',
    String? detail,
  }) {
    return showTransferNotification(
      title: fileName,
      body: status,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.cancelled,
      ongoing: false,
    );
  }

  Future<void> cancelTransferNotification(String transferId) async {
    _stopTransferNotificationAnimation(this, transferId);
    await _cancelAndroidLiveTransferNotification(transferId);
    await _cancelNotificationKey(this, _transferNotificationKey(transferId));
    _lastTransferNotificationPostTimeMs.remove(transferId);
  }
}
