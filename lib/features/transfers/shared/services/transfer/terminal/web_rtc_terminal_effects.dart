import 'dart:async';

import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

/// Side effects shared by remote and friend WebRTC receive finalization.
class WebRtcTerminalEffects {
  const WebRtcTerminalEffects._();

  static void recordProgress({
    required TransferProgressService service,
    required String? runtimeOwner,
    required String transferId,
    required WebRTCTransferFinalization finalization,
    required String defaultCancelActor,
  }) {
    if (runtimeOwner == null) return;
    if (finalization.isCancelled) {
      unawaited(service.markReceiverCancelled(
        senderUid: runtimeOwner,
        transferId: transferId,
        actor: finalization.actor ?? defaultCancelActor,
      ));
    } else if (finalization.isCompleted) {
      unawaited(service.markReceiverCompleted(
        senderUid: runtimeOwner,
        transferId: transferId,
      ));
    } else if (finalization.isSkipped) {
      unawaited(service.markReceiverSkipped(
        senderUid: runtimeOwner,
        transferId: transferId,
        detail: finalization.detail,
      ));
    } else {
      unawaited(service.markReceiverFailed(
        senderUid: runtimeOwner,
        transferId: transferId,
        reason: finalization.detail ?? 'Failed to save file',
      ));
    }
  }

  static void notify({
    required NotificationService service,
    required String transferId,
    required String fileName,
    required bool isDownload,
    required WebRTCTransferFinalization finalization,
  }) {
    if (finalization.isCancelled) {
      service.cancelledTransferNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: isDownload,
        detail: finalization.detail,
      );
    } else if (finalization.isCompleted) {
      service.completeTransferNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: isDownload,
        detail: isDownload && finalization.path != null
            ? TransferStringUtils.friendlyPath(finalization.path!)
            : null,
      );
    } else if (finalization.isSkipped) {
      service.skipTransferNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: isDownload,
        detail: finalization.detail ??
            (finalization.path == null
                ? null
                : TransferStringUtils.friendlyPath(finalization.path!)),
      );
    } else {
      service.failTransferNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: isDownload,
        status: isDownload
            ? 'Could not save on this device'
            : 'Recipient could not save the file',
        detail: finalization.detail,
      );
    }
  }
}
