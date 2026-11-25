part of '../friend_share_workflow.dart';

extension FriendSharePreflight on FriendShareWorkflow {
  Future<bool> _preflightSend(ShareableFile file, String friendUid,
      {String? friendName, bool offlineConfirmed = false}) async {
    if (file.size < 0) {
      AppToast.error(AppCopy.text('uiee58d1e6'),
          detail: AppCopy.text('uic554a193'));
      return false;
    }
    if (file.size > FriendShareWorkflow._maxFileSizeBytes) {
      final maxGb = (FriendShareWorkflow._maxFileSizeBytes / 1024 / 1024 / 1024)
          .toStringAsFixed(0);
      AppToast.error(AppCopy.text('uif1892a1a'),
          detail: AppCopy.text('ui3ee793bb', [(maxGb).toString()]));
      return false;
    }

    final supported = await _webRTCManager.verifyPeerConnectionSupport();
    if (!supported) {
      AppToast.error(AppCopy.text('ui625e6b4b'),
          detail: AppCopy.text('ui15fdc3ba'));
      return false;
    }

    _friendsService.ensureListening();
    await _friendsService.loadCachedFriends();
    try {
      final friend = _friendsService.friends
          .firstWhereOrNull((f) => f.friendUserId == friendUid);
      if (friend == null) {
        AppToast.error(AppCopy.text('uia7785792'),
            detail: AppCopy.text('uif572bb6b'));
        return false;
      }

      final isOnline = _friendsService.isFriendOnline(friendUid);
      if (!isOnline && !offlineConfirmed) {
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
      {String? friendName, bool offlineConfirmed = false}) async {
    if (files.isEmpty) return false;
    var totalSize = 0;
    for (final file in files) {
      if (file.size < 0) {
        AppToast.error(AppCopy.text('uiee58d1e6'),
            detail: AppCopy.text('uic554a193'));
        return false;
      }
      final maxGb = (FriendShareWorkflow._maxFileSizeBytes / 1024 / 1024 / 1024)
          .toStringAsFixed(0);
      if (file.size > FriendShareWorkflow._maxFileSizeBytes) {
        AppToast.error(AppCopy.text('uif1892a1a'),
            detail: AppCopy.text('ui3ee793bb', [(maxGb).toString()]));
        return false;
      }
      totalSize += file.size;
      if (totalSize > FriendShareWorkflow._maxFileSizeBytes) {
        AppToast.error(AppCopy.text('ui1ad8fd82'),
            detail: AppCopy.text('uif1a39bc', [(maxGb).toString()]));
        return false;
      }
    }

    final supported = await _webRTCManager.verifyPeerConnectionSupport();
    if (!supported) {
      AppToast.error(AppCopy.text('ui625e6b4b'),
          detail: AppCopy.text('ui15fdc3ba'));
      return false;
    }

    _friendsService.ensureListening();
    await _friendsService.loadCachedFriends();
    try {
      final friend = _friendsService.friends
          .firstWhereOrNull((f) => f.friendUserId == friendUid);
      if (friend == null) {
        AppToast.error(AppCopy.text('uia7785792'),
            detail: AppCopy.text('uif572bb6b'));
        return false;
      }

      final isOnline = _friendsService.isFriendOnline(friendUid);
      if (!isOnline && !offlineConfirmed) {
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

  /// The offline-recipient prompt to show before a job is queued, or `null`
  /// when the friend is online or presence is not known yet (preflight then
  /// decides). Synchronous so online sends are queued without a delay.
  Future<bool>? _offlinePromptBeforeQueue(
      String friendUid, String? friendName) {
    try {
      _friendsService.ensureListening();
      final friend = _friendsService.friends
          .firstWhereOrNull((f) => f.friendUserId == friendUid);
      if (friend == null || _friendsService.isFriendOnline(friendUid)) {
        return null;
      }
      final label = friendName ??
          (friend.friendDisplayName.isNotEmpty
              ? friend.friendDisplayName
              : friend.friendEmail);
      return _confirmOfflineSend(label);
    } catch (e) {
      Zap.log('FriendShare: offline check before queue skipped: $e');
      return null;
    }
  }

  Future<bool> _confirmOfflineSend(String friendLabel) async {
    final result = await Zap.dialog<bool>(
      AppDialog(
        titleText: AppCopy.text('uiad344b0c'),
        contentText: AppCopy.text('ui6683a89c', [(friendLabel).toString()]),
        actions: [
          AppButton(
            label: AppCopy.text('ui35afca3b'),
            variant: AppButtonVariant.secondary,
            onTap: () => Zap.back(result: false),
          ),
          AppButton(
            label: AppCopy.text('ui95b82514'),
            onTap: () => Zap.back(result: true),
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
      AppCopy.text('ui81d492e6'),
      detail: AppCopy.text('ui2bdd8816', [
        (_requestService.clientRateLimitMax).toString(),
        (windowLabel).toString(),
        (waitLabel).toString()
      ]),
    );
  }

  String _formatRateLimitWait(Duration wait) {
    final seconds = wait.inSeconds;
    if (seconds <= 0) return 'a moment';
    if (seconds < 60) return '${seconds}s';
    final minutes = (seconds / 60).ceil();
    return '${minutes}m';
  }

  /// Re-sends the request notification, bypassing the client debounce. Used
  /// when the recipient has not responded after a short wait.
  Future<void> _resendNudge(
    String friendUid,
    String filename, {
    String? requestId,
    int? fileCount,
    int? totalSize,
  }) {
    _lastNudgeTimes.remove(friendUid);
    return _nudgeFriend(
      friendUid,
      filename,
      requestId: requestId,
      fileCount: fileCount,
      totalSize: totalSize,
    );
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
      await zapInvokeFunction(null, 'SocialNudge', {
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
