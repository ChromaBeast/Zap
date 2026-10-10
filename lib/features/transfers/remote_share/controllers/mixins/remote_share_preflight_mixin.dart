part of '../remote_share_workflow.dart';

mixin _RemoteSharePreflightMixin on _RemoteShareStateMixin {
  bool? _peerConnectionSupported;

  Future<bool> _preflightFriendTransfer(
      ShareableFile file, String targetUid) async {
    if (file.size <= 0) {
      AppToast.error(AppCopy.text('uiee58d1e6'),
          detail: AppCopy.text('uic554a193'));
      return false;
    }
    if (file.size > _maxFileSizeBytes) {
      AppToast.error(AppCopy.text('uif1892a1a'),
          detail: AppCopy.text('ui3ee793bb', [
            ((_maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0))
                .toString()
          ]));
      return false;
    }
    _peerConnectionSupported ??=
        await _webRTCManager.verifyPeerConnectionSupport();
    if (!_peerConnectionSupported!) {
      AppToast.error(AppCopy.text('ui625e6b4b'),
          detail: AppCopy.text('ui15fdc3ba'));
      return false;
    }
    if (_friendsService.friends.isEmpty) {
      await _friendsService.loadCachedFriends();
    }
    _friendsService.ensureListening();
    final friend = _friendsService.friends
        .firstWhereOrNull((f) => f.friendUserId == targetUid);
    if (friend == null) {
      AppToast.error(AppCopy.text('uia7785792'),
          detail: AppCopy.text('uif572bb6b'));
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
        titleText: AppCopy.text('uiad344b0c'),
        contentText: AppCopy.text('ui6683a89c', [(friendLabel).toString()]),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(result: false),
        primaryLabel: AppCopy.text('ui95b82514'),
        onPrimary: () => Zap.back(result: true),
      ),
    );
    return result ?? false;
  }
}
