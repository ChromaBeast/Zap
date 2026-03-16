part of 'remote_share_controller.dart';

mixin _RemoteSharePreflightMixin on _RemoteShareStateMixin {
  Future<bool> _preflightFriendTransfer(
      PlatformFile file, String targetUid) async {
    if (file.size <= 0) {
      AppToast.error('Invalid file', detail: 'File size is not valid.');
      return false;
    }
    if (file.size > _maxFileSizeBytes) {
      AppToast.error('File too large',
          detail:
              'Max size is ${(_maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
      return false;
    }
    if (!await _webRTCManager.verifyPeerConnectionSupport()) {
      AppToast.error('WebRTC not supported',
          detail: 'This device cannot establish peer connections.');
      return false;
    }
    final friend = _friendsService.friends
        .firstWhereOrNull((f) => f.friendUserId == targetUid);
    if (friend == null) {
      AppToast.error('Friend required',
          detail: 'You can only send files to friends.');
      return false;
    }
    if (!friend.isOnline.value) {
      final label = friend.friendDisplayName.isNotEmpty
          ? friend.friendDisplayName
          : friend.friendEmail;
      return _confirmOfflineSend(label);
    }
    return true;
  }

  Future<bool> _confirmOfflineSend(String friendLabel) async {
    final result = await Get.dialog<bool>(
      AppDialog(
        titleText: 'Friend appears offline',
        contentText: '$friendLabel appears offline. Send the request anyway?',
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Send Anyway')),
        ],
      ),
    );
    return result ?? false;
  }
}
