part of '../remote_share_workflow.dart';

mixin _RemoteShareNudgeMixin on _RemoteShareStateMixin {
  DateTime? _getLastNudgeTime(String id) {
    final inMemory = _lastNudgeTimes[id];
    if (inMemory != null) return inMemory;
    try {
      final ms = GetStorage().read<int>('zap_last_nudge_$id');
      if (ms != null) {
        final dt = DateTime.fromMillisecondsSinceEpoch(ms);
        _lastNudgeTimes[id] = dt;
        return dt;
      }
    } catch (_) {}
    return null;
  }

  void _recordNudgeTime(String id) {
    final now = DateTime.now();
    _lastNudgeTimes[id] = now;
    try {
      GetStorage().write('zap_last_nudge_$id', now.millisecondsSinceEpoch);
    } catch (_) {}
  }

  @override
  Future<void> _sendSocialNudge(
      String recipientUid, String recipientDeviceId, String filename,
      {int? fileCount, int? totalSize}) async {
    final lastNudge = _getLastNudgeTime(recipientDeviceId);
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
      await zapInvokeFunction(null, 'SocialNudge', {
        'senderId': _authService.currentUser?.uid,
        'senderDeviceId': senderDeviceId,
        'recipientUid': recipientUid,
        'recipientDeviceId': recipientDeviceId,
        'filename': filename,
        if (fileCount != null) 'fileCount': fileCount,
        if (totalSize != null) 'totalSize': totalSize,
      });
      _recordNudgeTime(recipientDeviceId);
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
    final lastNudge = _getLastNudgeTime(friendUid);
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
      await zapInvokeFunction(null, 'SocialNudge', {
        'senderId': _authService.currentUser?.uid,
        'senderDeviceId': senderDeviceId,
        'recipientUid': friendUid,
        if (requestId != null) 'requestId': requestId,
        'filename': filename,
        if (fileCount != null) 'fileCount': fileCount,
        if (totalSize != null) 'totalSize': totalSize,
      });
      _recordNudgeTime(friendUid);
      Zap.log('Friend nudge sent to $friendUid');
    } catch (e) {
      Zap.log('Friend nudge failed (non-fatal): $e');
    }
  }
}
