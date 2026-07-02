part of '../remote_share_workflow.dart';

mixin _RemoteShareNudgeMixin on _RemoteShareStateMixin {
  @override
  Future<void> _sendSocialNudge(
      String recipientUid, String recipientDeviceId, String filename,
      {int? fileCount, int? totalSize}) async {
    final lastNudge = _lastNudgeTimes[recipientDeviceId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        Zap.log('Social nudge debounced for $recipientDeviceId '
            '(${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }
    try {
      await ensureCallableAuthReady(requireVerifiedEmail: true);
      final senderDeviceId = _deviceService.currentDeviceId;
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'senderDeviceId': senderDeviceId,
        'recipientUid': recipientUid,
        'recipientDeviceId': recipientDeviceId,
        'filename': filename,
        if (fileCount != null) 'fileCount': fileCount,
        if (totalSize != null) 'totalSize': totalSize,
      });
      _lastNudgeTimes[recipientDeviceId] = DateTime.now();
      Zap.log('Social nudge sent to $recipientUid/$recipientDeviceId');
    } catch (e) {
      Zap.log('Social nudge failed: $e');
    }
  }

  @override
  Future<void> _sendFriendNudge(
    String friendUid,
    String filename, {
    String? requestId,
    int? fileCount,
    int? totalSize,
  }) async {
    final lastNudge = _lastNudgeTimes[friendUid];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        Zap.log('Friend nudge debounced for $friendUid '
            '(${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }
    try {
      await ensureCallableAuthReady(requireVerifiedEmail: true);
      final senderDeviceId = _deviceService.currentDeviceId;
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'senderDeviceId': senderDeviceId,
        'recipientUid': friendUid,
        if (requestId != null) 'requestId': requestId,
        'filename': filename,
        if (fileCount != null) 'fileCount': fileCount,
        if (totalSize != null) 'totalSize': totalSize,
      });
      _lastNudgeTimes[friendUid] = DateTime.now();
      Zap.log('Friend nudge sent to $friendUid');
    } catch (e) {
      Zap.log('Friend nudge failed (non-fatal): $e');
    }
  }
}
