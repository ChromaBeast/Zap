part of '../remote_share_workflow.dart';

mixin _RemoteShareNudgeMixin on _RemoteShareStateMixin {
  @override
  Future<void> _sendSocialNudge(
      String recipientUid, String recipientDeviceId, String filename) async {
    final lastNudge = _lastNudgeTimes[recipientDeviceId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        AppResources.log('Social nudge debounced for $recipientDeviceId '
            '(${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }
    try {
      final senderDeviceId = _deviceService.currentDeviceId;
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'senderDeviceId': senderDeviceId,
        'recipientUid': recipientUid,
        'recipientDeviceId': recipientDeviceId,
        'filename': filename,
      });
      _lastNudgeTimes[recipientDeviceId] = DateTime.now();
      AppResources.log('Social nudge sent to $recipientUid/$recipientDeviceId');
    } catch (e) {
      AppResources.log('Social nudge failed: $e');
    }
  }

  @override
  Future<void> _sendFriendNudge(String friendUid, String filename) async {
    final lastNudge = _lastNudgeTimes[friendUid];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        AppResources.log('Friend nudge debounced for $friendUid '
            '(${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }
    try {
      final senderDeviceId = _deviceService.currentDeviceId;
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'senderDeviceId': senderDeviceId,
        'recipientUid': friendUid,
        'filename': filename,
      });
      _lastNudgeTimes[friendUid] = DateTime.now();
      AppResources.log('Friend nudge sent to $friendUid');
    } catch (e) {
      AppResources.log('Friend nudge failed (non-fatal): $e');
    }
  }
}
