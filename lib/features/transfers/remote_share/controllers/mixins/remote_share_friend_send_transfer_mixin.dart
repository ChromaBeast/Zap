part of '../remote_share_controller.dart';

mixin _RemoteShareFriendSendTransferMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareDirectTransferMixin {
  @override
  Future<void> _startTransferToUserDevice(
      ShareableFile file, String targetUid, String targetDeviceId,
      {String? transferId}) async {
    await _sendDirectFileToTarget(
      file: file,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: targetUid,
      telemetryType: 'remote_friend_direct_send',
      preference: DirectTransferPreference.auto,
      transferId: transferId,
    );
  }
}
