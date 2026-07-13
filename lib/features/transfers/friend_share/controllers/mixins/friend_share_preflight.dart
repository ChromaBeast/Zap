part of '../friend_share_workflow.dart';

extension FriendSharePreflight on FriendShareWorkflow {
  Future<bool> _preflightSend(ShareableFile file, String friendUid,
      {String? friendName}) async {
    if (file.size <= 0) {
      AppToast.error('Invalid file', detail: 'File size is not valid.');
      return false;
    }
    if (file.size > FriendShareWorkflow._maxFileSizeBytes) {
      AppToast.error('File too large',
          detail:
              'Max size is ${(FriendShareWorkflow._maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
      return false;
    }

    final supported = await _webRTCManager.verifyPeerConnectionSupport();
    if (!supported) {
      AppToast.error('WebRTC not supported',
          detail: 'This device cannot establish peer connections.');
      return false;
    }

    _friendsService.ensureListening();
    await _friendsService.loadCachedFriends();
    try {
      final friend = _friendsService.friends
          .firstWhereOrNull((f) => f.friendUserId == friendUid);
      if (friend == null) {
        AppToast.error('Friend required',
            detail: 'You can only send files to friends.');
        return false;
      }

      final isOnline = _friendsService.isFriendOnline(friendUid);
      if (!isOnline) {
        final label = friendName ??
            (friend.friendDisplayName.isNotEmpty
                ? friend.friendDisplayName
                : friend.friendEmail);
        final proceed = await _confirmOfflineSend(label);
        return proceed;
      }

      return true;
    } catch (e) {
      Zap.log('FriendShare: preflight send failed: $e');
      return false;
    }
  }

  Future<bool> _preflightBatchSend(List<ShareableFile> files, String friendUid,
      {String? friendName}) async {
    if (files.isEmpty) return false;
    var totalSize = 0;
    for (final file in files) {
      if (file.size <= 0) {
        AppToast.error('Invalid file', detail: 'File size is not valid.');
        return false;
      }
      if (file.size > FriendShareWorkflow._maxFileSizeBytes) {
        AppToast.error('File too large',
            detail:
                'Max size is ${(FriendShareWorkflow._maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
        return false;
      }
      totalSize += file.size;
      if (totalSize > FriendShareWorkflow._maxFileSizeBytes) {
        AppToast.error('Batch too large',
            detail:
                'Total size exceeds ${(FriendShareWorkflow._maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
        return false;
      }
    }

    final supported = await _webRTCManager.verifyPeerConnectionSupport();
    if (!supported) {
      AppToast.error('WebRTC not supported',
          detail: 'This device cannot establish peer connections.');
      return false;
    }

    _friendsService.ensureListening();
    await _friendsService.loadCachedFriends();
    try {
      final friend = _friendsService.friends
          .firstWhereOrNull((f) => f.friendUserId == friendUid);
      if (friend == null) {
        AppToast.error('Friend required',
            detail: 'You can only send files to friends.');
        return false;
      }

      final isOnline = _friendsService.isFriendOnline(friendUid);
      if (!isOnline) {
        final label = friendName ??
            (friend.friendDisplayName.isNotEmpty
                ? friend.friendDisplayName
                : friend.friendEmail);
        final proceed = await _confirmOfflineSend(label);
        return proceed;
      }

      return true;
    } catch (e) {
      Zap.log('FriendShare: preflight batch send failed: $e');
      return false;
    }
  }

  Future<bool> _confirmOfflineSend(String friendLabel) async {
    final result = await Zap.dialog<bool>(
      AppDialog(
        titleText: 'Friend appears offline',
        contentText: '$friendLabel appears offline. Send the request anyway?',
        actions: [
          TextButton(
            onPressed: () => Zap.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Zap.back(result: true),
            child: const Text('Send Anyway'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _applyRateLimitToTransfers(
      Iterable<String> transferIds, String friendUid,
      {Duration? retryAfter, required bool serverTriggered}) {
    if (serverTriggered) {
      _requestService.markRateLimited(friendUid);
    }

    final wait = retryAfter ?? _requestService.rateLimitRemaining(friendUid);
    final waitLabel = wait != null ? _formatRateLimitWait(wait) : 'a moment';
    final status =
        wait != null ? 'Rate limited (retry in $waitLabel)' : 'Rate limited';
    final detail = wait != null
        ? 'Retry in $waitLabel'
        : (serverTriggered ? 'Server rate limit' : 'Client rate limit');

    for (final id in transferIds) {
      _update(id, status: status, detail: detail);
      _scheduleCleanup(id);
      _telemetry.end(id, 'rate-limited', data: {
        'retryAfterSeconds': wait?.inSeconds,
        'source': serverTriggered ? 'server' : 'client',
      });
    }
    final windowMinutes = _requestService.clientRateLimitWindow.inMinutes;
    final windowLabel =
        windowMinutes <= 1 ? 'minute' : '$windowMinutes minutes';
    AppToast.info(
      'Rate limit reached',
      detail:
          'You can send up to ${_requestService.clientRateLimitMax} request(s) '
          'per $windowLabel to the same recipient. Try again in $waitLabel.',
    );
  }

  String _formatRateLimitWait(Duration wait) {
    final seconds = wait.inSeconds;
    if (seconds <= 0) return 'a moment';
    if (seconds < 60) return '${seconds}s';
    final minutes = (seconds / 60).ceil();
    return '${minutes}m';
  }

  Future<void> _nudgeFriend(
    String friendUid,
    String filename, {
    String? requestId,
    int? fileCount,
    int? totalSize,
  }) async {
    final lastNudge = _lastNudgeTimes[friendUid];
    if (lastNudge != null &&
        DateTime.now().difference(lastNudge).inSeconds <
            FriendShareWorkflow._nudgeDebounceSeconds) {
      return;
    }
    try {
      await ensureCallableAuthReady(requireVerifiedEmail: true);
      await FirebaseFunctions.instance.httpsCallable('SocialNudge').call({
        'senderId': _authService.currentUser?.uid,
        'senderDeviceId': _deviceService.currentDeviceId,
        'recipientUid': friendUid,
        if (requestId != null) 'requestId': requestId,
        'filename': filename,
        if (fileCount != null) 'fileCount': fileCount,
        if (totalSize != null) 'totalSize': totalSize,
      });
      _lastNudgeTimes[friendUid] = DateTime.now();
    } catch (e) {
      Zap.log('FriendShare: nudge failed (non-fatal): $e');
    }
  }
}
