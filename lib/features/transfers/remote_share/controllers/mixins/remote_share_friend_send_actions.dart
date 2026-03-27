part of '../remote_share_controller.dart';

mixin _RemoteShareFriendSendActionsMixin on _RemoteShareStateMixin {
  void _scheduleRemoteFriendRetry({
    required ShareableFile file,
    required String targetUid,
    required String transferId,
    String label = 'Retry',
  }) {
    _setTransferActions(
      transferId,
      primaryLabel: label,
      primaryAction: () {
        _setTransferActions(transferId);
        unawaited(initiateUserTransfer(
          file,
          targetUid,
          transferId: transferId,
        ));
      },
      secondaryLabel: 'Dismiss',
      secondaryAction: () {
        _clearRemoteRecovery([transferId]);
        _dismissRemoteTransfer(this, transferId);
      },
    );
  }
}
