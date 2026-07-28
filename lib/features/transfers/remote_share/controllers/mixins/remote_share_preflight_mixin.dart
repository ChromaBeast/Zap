part of '../remote_share_workflow.dart';

mixin _RemoteSharePreflightMixin on _RemoteShareStateMixin {
  bool? _peerConnectionSupported;

  Future<bool> _preflightFriendTransfer(
      ShareableFile file, String targetUid) async {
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
    _peerConnectionSupported ??=
        await _webRTCManager.verifyPeerConnectionSupport();
    if (!_peerConnectionSupported!) {
      AppToast.error('WebRTC not supported',
          detail: 'This device cannot establish peer connections.');
      return false;
    }
    if (_friendsService.friends.isEmpty) {
      await _friendsService.loadCachedFriends();
    }
    _friendsService.ensureListening();
    final friend = _friendsService.friends
        .firstWhereOrNull((f) => f.friendUserId == targetUid);
    if (friend == null) {
      AppToast.error('Friend required',
          detail: 'You can only send files to friends.');
      return false;
    }
    unawaited(_webRTCManager.prewarmConnectionResources().catchError((error) {
      Zap.log('RemoteShare: prewarmConnectionResources failed: $error');
    }));
    if (!friend.isOnline.value) {
      final label = friend.friendDisplayName.isNotEmpty
          ? friend.friendDisplayName
          : friend.friendEmail;
      return _confirmOfflineSend(label);
    }
    return true;
  }

  Future<bool> _confirmOfflineSend(String friendLabel) async {
    final result = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Friend appears offline',
        contentText: '$friendLabel appears offline. Send the request anyway?',
        secondaryLabel: 'Cancel',
        onSecondary: () => Zap.back(result: false),
        primaryLabel: 'Send Anyway',
        onPrimary: () => Zap.back(result: true),
      ),
    );
    return result ?? false;
  }
}
