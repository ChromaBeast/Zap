part of '../remote_share_workflow.dart';

mixin _RemoteShareFriendSendTransferMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareDirectTransferMixin {
  @override
  Future<void> _startTransferToUserDevice(
      ShareableFile file, String targetUid, String targetDeviceId,
      {String? transferId, String? friendRequestId}) async {
    final friend = _friendsService.friends
        .firstWhereOrNull((item) => item.friendUserId == targetUid);
    final displayName = friend?.friendDisplayName.trim().isNotEmpty == true
        ? friend!.friendDisplayName
        : friend?.friendEmail ?? targetUid;
    await _sendDirectFileToTarget(
      file: file,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: 'remote_friend_direct_send',
      preference: DirectTransferPreference.auto,
      transferId: transferId,
      friendRequestId: friendRequestId,
    );
  }
}
