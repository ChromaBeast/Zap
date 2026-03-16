part of 'friend_share_controller.dart';

extension FriendShareSender on FriendShareController {
  /// Initiate a file transfer to a friend.
  Future<void> sendToFriend(PlatformFile file, String friendUid,
      {String? friendName, String? transferId}) async {
    final preflightOk =
        await _preflightSend(file, friendUid, friendName: friendName);
    if (!preflightOk) return;

    final effectiveId = transferId ?? _newTransferId();
    if (!_transfers.containsKey(effectiveId)) {
      _addTransfer(effectiveId, file.name, isDownload: false);
    }
    _setAction(effectiveId);
    _update(effectiveId, status: 'Preparing...');
    _telemetry.start(effectiveId, type: 'friend_send', context: {
      'friendUid': friendUid,
      if (friendName != null) 'friendName': friendName,
      'fileName': file.name,
      'fileSize': file.size,
    });

    final rateWait = _requestService.rateLimitRemaining(friendUid);
    if (rateWait != null) {
      _applyRateLimitToTransfers([effectiveId], friendUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      // 1) Create progress node before recipient watches.
      _update(effectiveId, status: 'Preparing transfer...');
      await _progressService.createProgressNode(
        transferId: effectiveId,
        recipientUid: friendUid,
        fileName: file.name,
        fileSize: file.size,
      );
      _telemetry.event(effectiveId, 'progress_node_created');

      // 2) Nudge + request (include transferId so recipient watches right node).
      _update(effectiveId, status: 'Notifying friend...');
      await _nudgeFriend(friendUid, file.name);
      final requestId = await _requestService.sendRequest(
        recipientUid: friendUid,
        fileName: file.name,
        fileSize: file.size,
        senderTransferId: effectiveId,
      );
      _requestService.recordRequestSent(friendUid);
      _telemetry.event(effectiveId, 'request_sent',
          data: {'requestId': requestId});

      _update(effectiveId, status: 'Waiting for acceptance...');

      // 3) Show a loading overlay while waiting (60s timeout).
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      final completer = Completer<String?>();
      StreamSubscription<DatabaseEvent>? sub;
      Timer? timeout;

      sub = _requestService.watchRequest(friendUid, requestId).listen((event) {
        final data = event.snapshot.value as Map?;
        if (data == null) return;
        final status = data['status'];
        if (status == 'accepted') {
          final deviceId = data['acceptedDeviceId'] as String?;
          sub?.cancel();
          timeout?.cancel();
          completer.complete(deviceId);
        } else if (status == 'rejected' || status == 'cancelled') {
          sub?.cancel();
          timeout?.cancel();
          completer.complete(null);
        }
      });

      timeout = Timer(const Duration(seconds: 60), () {
        sub?.cancel();
        if (!completer.isCompleted) completer.complete(null);
      });

      final acceptedDeviceId = await completer.future;
      if (Get.isDialogOpen ?? false) Get.back();

      if (acceptedDeviceId == null) {
        _requestService.deleteRequest(requestId, recipientUid: friendUid);
        await _progressService.markCancelled(effectiveId);
        _update(effectiveId, status: 'Rejected or timed out');
        _scheduleCleanup(effectiveId);
        AppToast.info('Friend did not accept the transfer');
        _telemetry.end(effectiveId, 'no-accept');
        return;
      }

      _requestService.deleteRequest(requestId, recipientUid: friendUid);

      // 4) WebRTC connect.
      _update(effectiveId, status: 'Connecting...');
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        _update(effectiveId, status: 'Failed (prepare)',
            detail: 'Device not ready');
        _telemetry.end(effectiveId, 'no-device-id');
        return;
      }

      final sessionId = await _sessionService.createSession(
        recipientUid: friendUid,
        recipientDeviceId: acceptedDeviceId,
        senderDeviceId: myDeviceId,
      );
      _telemetry.event(effectiveId, 'session_created',
          data: {'sessionId': sessionId});

      await _webRTCManager.startConnection(acceptedDeviceId,
          targetUserId: friendUid, transferSessionId: sessionId);
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
      _update(effectiveId, status: 'Sending...');
      _telemetry.event(effectiveId, 'webrtc_connected');

      // 5) Send data (onProgress updates local sender UI + RTDB node).
      await _webRTCManager.sendData(
        transferId: effectiveId,
        name: file.name,
        size: file.size,
        createStream: (offset) {
          if (kIsWeb) {
            return file.readStream ?? Stream.value(file.bytes!.toList());
          } else {
            return File(file.path!).openRead(offset);
          }
        },
      );

      await _progressService.markDone(effectiveId);
      _update(effectiveId, status: 'Completed', progress: 1.0);
      _scheduleCleanup(effectiveId);
      _telemetry.end(effectiveId, 'completed');
    } on TimeoutException {
      _update(effectiveId,
          status: 'Failed (connect)',
          detail: 'Connection timed out. Please retry.');
      await _progressService.markCancelled(effectiveId);
      _scheduleCleanup(effectiveId);
      AppToast.error('Connection timed out',
          detail: 'Check your network and try again.');
      _telemetry.end(effectiveId, 'timeout');
      return;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        await _progressService.markCancelled(effectiveId);
        _applyRateLimitToTransfers([effectiveId], friendUid,
            serverTriggered: true);
        return;
      }
      _update(effectiveId, status: 'Failed (request)', detail: e.message ?? e.code);
      await _progressService.markCancelled(effectiveId);
      _scheduleCleanup(effectiveId);
      AppToast.error('Transfer request failed', detail: e.message ?? e.code);
      Get.log('FriendShare: sendToFriend failed: ${e.code} ${e.message}');
      _telemetry.end(effectiveId, 'failed',
          data: {'code': e.code, 'message': e.message});
      return;
    } catch (e) {
      _update(effectiveId, status: 'Failed (send)',
          detail: e.toString().split('\n').first);
      await _progressService.markCancelled(effectiveId);
      Get.log('FriendShare: sendToFriend failed: $e');
      _telemetry.end(effectiveId, 'failed', data: {'error': e.toString()});
    }
  }

  /// Initiate a batch transfer (single request, single accept, multiple files).
  Future<void> sendBatchToFriend(List<PlatformFile> files, String friendUid,
      {String? friendName, List<String>? transferIds}) async {
    if (files.isEmpty) return;
    final preflightOk =
        await _preflightBatchSend(files, friendUid, friendName: friendName);
    if (!preflightOk) return;

    final providedIds =
        (transferIds != null && transferIds.length == files.length)
            ? transferIds
            : null;
    final batchId = DateTime.now().millisecondsSinceEpoch.toString();
    final descriptors = <_BatchFileDescriptor>[];
    for (var i = 0; i < files.length; i += 1) {
      final file = files[i];
      final transferId = providedIds?[i] ?? _newTransferId(i);
      if (!_transfers.containsKey(transferId)) {
        _addTransfer(transferId, file.name, isDownload: false);
      }
      _setAction(transferId);
      _update(transferId, status: 'Preparing...');
      _telemetry.start(transferId, type: 'friend_send', context: {
        'batchId': batchId,
        'index': i + 1,
        'count': files.length,
        'friendUid': friendUid,
        if (friendName != null) 'friendName': friendName,
        'fileName': file.name,
        'fileSize': file.size,
      });
      descriptors.add(_BatchFileDescriptor(file: file, transferId: transferId));
    }

    final rateWait = _requestService.rateLimitRemaining(friendUid);
    if (rateWait != null) {
      _applyRateLimitToTransfers(
        descriptors.map((d) => d.transferId),
        friendUid,
        retryAfter: rateWait,
        serverTriggered: false,
      );
      return;
    }

    try {
      // Create progress nodes first.
      for (final desc in descriptors) {
        _update(desc.transferId, status: 'Preparing transfer...');
        await _progressService.createProgressNode(
          transferId: desc.transferId,
          recipientUid: friendUid,
          fileName: desc.file.name,
          fileSize: desc.file.size,
        );
        _telemetry.event(desc.transferId, 'progress_node_created');
      }

      final totalSize =
          descriptors.fold<int>(0, (sum, d) => sum + d.file.size);
      final summaryName = '${descriptors.length} files';

      _updateBatchStatus(descriptors, 'Notifying friend...');
      await _nudgeFriend(friendUid, summaryName);

      final requestId = await _requestService.sendRequest(
        recipientUid: friendUid,
        fileName: summaryName,
        fileSize: totalSize,
        files: descriptors
            .map((d) => {
                  'fileName': d.file.name,
                  'fileSize': d.file.size,
                  'senderTransferId': d.transferId,
                })
            .toList(),
      );
      _requestService.recordRequestSent(friendUid);
      _telemetry.event(descriptors.first.transferId, 'request_sent',
          data: {'requestId': requestId});

      _updateBatchStatus(descriptors, 'Waiting for acceptance...');

      // Wait for accept once.
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      final completer = Completer<String?>();
      StreamSubscription<DatabaseEvent>? sub;
      Timer? timeout;

      sub = _requestService.watchRequest(friendUid, requestId).listen((event) {
        final data = event.snapshot.value as Map?;
        if (data == null) return;
        final status = data['status'];
        if (status == 'accepted') {
          final deviceId = data['acceptedDeviceId'] as String?;
          sub?.cancel();
          timeout?.cancel();
          completer.complete(deviceId);
        } else if (status == 'rejected' || status == 'cancelled') {
          sub?.cancel();
          timeout?.cancel();
          completer.complete(null);
        }
      });

      timeout = Timer(const Duration(seconds: 60), () {
        sub?.cancel();
        if (!completer.isCompleted) completer.complete(null);
      });

      final acceptedDeviceId = await completer.future;
      if (Get.isDialogOpen ?? false) Get.back();

      if (acceptedDeviceId == null) {
        _requestService.deleteRequest(requestId, recipientUid: friendUid);
        for (final desc in descriptors) {
          await _progressService.markCancelled(desc.transferId);
          _update(desc.transferId, status: 'Rejected or timed out');
          _scheduleCleanup(desc.transferId);
          _telemetry.end(desc.transferId, 'no-accept');
        }
        AppToast.info('Friend did not accept the transfer');
        return;
      }

      _requestService.deleteRequest(requestId, recipientUid: friendUid);

      // WebRTC connect once.
      _updateBatchStatus(descriptors, 'Connecting...');
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        for (final desc in descriptors) {
          _update(desc.transferId,
              status: 'Failed (prepare)', detail: 'Device not ready');
          await _progressService.markCancelled(desc.transferId);
          _scheduleCleanup(desc.transferId);
          _telemetry.end(desc.transferId, 'no-device-id');
        }
        return;
      }

      final sessionId = await _sessionService.createSession(
        recipientUid: friendUid,
        recipientDeviceId: acceptedDeviceId,
        senderDeviceId: myDeviceId,
      );
      _telemetry.event(descriptors.first.transferId, 'session_created',
          data: {'sessionId': sessionId});

      await _webRTCManager.startConnection(acceptedDeviceId,
          targetUserId: friendUid, transferSessionId: sessionId);
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);

      for (final desc in descriptors) {
        _update(desc.transferId, status: 'Sending...');
        _telemetry.event(desc.transferId, 'webrtc_connected');
        try {
          await _webRTCManager.sendData(
            transferId: desc.transferId,
            name: desc.file.name,
            size: desc.file.size,
            createStream: (offset) {
              if (kIsWeb) {
                return desc.file.readStream ??
                    Stream.value(desc.file.bytes!.toList());
              } else {
                return File(desc.file.path!).openRead(offset);
              }
            },
          );
          await _progressService.markDone(desc.transferId);
          _update(desc.transferId, status: 'Completed', progress: 1.0);
          _scheduleCleanup(desc.transferId);
          _telemetry.end(desc.transferId, 'completed');
        } catch (e) {
          final detail = e.toString().split('\n').first;
          _update(desc.transferId, status: 'Failed (send)', detail: detail);
          await _progressService.markCancelled(desc.transferId);
          _scheduleCleanup(desc.transferId);
          _telemetry
              .end(desc.transferId, 'failed', data: {'error': e.toString()});
        }
      }

    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        for (final desc in descriptors) {
          await _progressService.markCancelled(desc.transferId);
        }
        _applyRateLimitToTransfers(
          descriptors.map((d) => d.transferId),
          friendUid,
          serverTriggered: true,
        );
        return;
      }
      for (final desc in descriptors) {
        _update(desc.transferId,
            status: 'Failed (request)', detail: e.message ?? e.code);
        await _progressService.markCancelled(desc.transferId);
        _scheduleCleanup(desc.transferId);
        _telemetry.end(desc.transferId, 'failed',
            data: {'code': e.code, 'message': e.message});
      }
      AppToast.error('Transfer request failed', detail: e.message ?? e.code);
      Get.log('FriendShare: sendBatchToFriend failed: ${e.code} ${e.message}');
    } catch (e) {
      final detail = e.toString().split('\n').first;
      for (final desc in descriptors) {
        _update(desc.transferId, status: 'Failed (send)', detail: detail);
        await _progressService.markCancelled(desc.transferId);
        _scheduleCleanup(desc.transferId);
        _telemetry.end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
      Get.log('FriendShare: sendBatchToFriend failed: $e');
    }
  }

  Future<void> queueSendToFriend(PlatformFile file, String friendUid,
      {String? friendName}) async {
    return queueSendBatch([file], friendUid, friendName: friendName);
  }

  Future<void> queueSendBatch(List<PlatformFile> files, String friendUid,
      {String? friendName}) async {
    if (files.isEmpty) return;

    final rateWait = _requestService.rateLimitRemaining(friendUid);
    if (rateWait != null) {
      final descriptors = _buildDescriptors(files);
      for (final desc in descriptors) {
        if (!_transfers.containsKey(desc.transferId)) {
          _addTransfer(desc.transferId, desc.file.name, isDownload: false);
        }
      }
      _applyRateLimitToTransfers(
        descriptors.map((d) => d.transferId),
        friendUid,
        retryAfter: rateWait,
        serverTriggered: false,
      );
      final waitLabel = _formatRateLimitWait(rateWait);
      final windowMinutes = _requestService.clientRateLimitWindow.inMinutes;
      final windowLabel =
          windowMinutes <= 1 ? 'minute' : '$windowMinutes minutes';
      AppToast.info(
        'Rate limit reached',
        detail:
            'You can send up to ${_requestService.clientRateLimitMax} request(s) '
            'per $windowLabel to the same recipient. Try again in $waitLabel.',
      );
      return;
    }

    final descriptors = _buildDescriptors(files);
    final completer = Completer<void>();
    _sendQueue.add(_QueuedFriendTransfer(
      descriptors: descriptors,
      friendUid: friendUid,
      friendName: friendName,
      completer: completer,
    ));

    _markQueuedTransfers(descriptors);
    _refreshQueuePositions();

    if (_sendQueue.length > 1) {
      AppToast.info('Queued ${_sendQueue.length} transfer(s)');
    }

    if (!_isProcessingQueue) {
      unawaited(_processSendQueue());
    }

    return completer.future;
  }

  Future<void> _processSendQueue() async {
    _isProcessingQueue = true;
    while (_sendQueue.isNotEmpty) {
      final job = _sendQueue.removeAt(0);
      try {
        final descriptors = job.descriptors;
        if (descriptors.isEmpty) {
          job.completer.complete();
          _refreshQueuePositions();
          continue;
        }

        for (final desc in descriptors) {
          _setAction(desc.transferId);
          _update(desc.transferId, detail: '');
        }

        if (descriptors.length == 1) {
          final desc = descriptors.first;
          await sendToFriend(desc.file, job.friendUid,
              friendName: job.friendName, transferId: desc.transferId);
        } else {
          await sendBatchToFriend(
            descriptors.map((d) => d.file).toList(),
            job.friendUid,
            friendName: job.friendName,
            transferIds: descriptors.map((d) => d.transferId).toList(),
          );
        }
      } catch (e) {
        Get.log('FriendShare: queue item failed: $e');
      }
      job.completer.complete();
      _refreshQueuePositions();
    }
    _isProcessingQueue = false;
  }

  void _markQueuedTransfers(List<_BatchFileDescriptor> descriptors) {
    for (final desc in descriptors) {
      if (!_transfers.containsKey(desc.transferId)) {
        _addTransfer(desc.transferId, desc.file.name, isDownload: false);
      }
      _update(desc.transferId, status: 'Queued');
      _setAction(desc.transferId,
          label: 'Cancel', action: () => _cancelQueuedTransfer(desc.transferId));
    }
  }

  void _cancelQueuedTransfer(String transferId) {
    for (final job in _sendQueue) {
      final idx =
          job.descriptors.indexWhere((d) => d.transferId == transferId);
      if (idx == -1) continue;
      final desc = job.descriptors.removeAt(idx);
      _setAction(desc.transferId);
      _update(desc.transferId, status: 'Cancelled', detail: 'Removed from queue');
      _scheduleCleanup(desc.transferId);
      _telemetry.end(desc.transferId, 'cancelled',
          data: {'reason': 'queue_cancelled'});

      if (job.descriptors.isEmpty) {
        _sendQueue.remove(job);
        job.completer.complete();
      }
      _refreshQueuePositions();
      return;
    }
  }

  void _refreshQueuePositions() {
    var position = 1;
    for (final job in _sendQueue) {
      for (final desc in job.descriptors) {
        _update(desc.transferId, detail: 'Queue position $position');
        position += 1;
      }
    }
  }

  List<_BatchFileDescriptor> _buildDescriptors(List<PlatformFile> files) {
    final descriptors = <_BatchFileDescriptor>[];
    for (var i = 0; i < files.length; i += 1) {
      descriptors.add(_BatchFileDescriptor(
        file: files[i],
        transferId: _newTransferId(i),
      ));
    }
    return descriptors;
  }

  Future<bool> _preflightSend(PlatformFile file, String friendUid,
      {String? friendName}) async {
    if (file.size <= 0) {
      AppToast.error('Invalid file', detail: 'File size is not valid.');
      return false;
    }
    if (file.size > FriendShareController._maxFileSizeBytes) {
      AppToast.error('File too large',
          detail:
              'Max size is ${(FriendShareController._maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
      return false;
    }

    final supported = await _webRTCManager.verifyPeerConnectionSupport();
    if (!supported) {
      AppToast.error('WebRTC not supported',
          detail: 'This device cannot establish peer connections.');
      return false;
    }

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
  }

  Future<bool> _preflightBatchSend(List<PlatformFile> files, String friendUid,
      {String? friendName}) async {
    if (files.isEmpty) return false;
    var totalSize = 0;
    for (final file in files) {
      if (file.size <= 0) {
        AppToast.error('Invalid file', detail: 'File size is not valid.');
        return false;
      }
      if (file.size > FriendShareController._maxFileSizeBytes) {
        AppToast.error('File too large',
            detail:
                'Max size is ${(FriendShareController._maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
        return false;
      }
      totalSize += file.size;
      if (totalSize > FriendShareController._maxFileSizeBytes) {
        AppToast.error('Batch too large',
            detail:
                'Total size exceeds ${(FriendShareController._maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
        return false;
      }
    }

    final supported = await _webRTCManager.verifyPeerConnectionSupport();
    if (!supported) {
      AppToast.error('WebRTC not supported',
          detail: 'This device cannot establish peer connections.');
      return false;
    }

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
  }

  Future<bool> _confirmOfflineSend(String friendLabel) async {
    final result = await Get.dialog<bool>(
      AppDialog(
        titleText: 'Friend appears offline',
        contentText: '$friendLabel appears offline. Send the request anyway?',
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Send Anyway'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _applyRateLimitToTransfers(Iterable<String> transferIds, String friendUid,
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
    final windowLabel = windowMinutes <= 1 ? 'minute' : '$windowMinutes minutes';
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

  Future<void> _nudgeFriend(String friendUid, String filename) async {
    final lastNudge = _lastNudgeTimes[friendUid];
    if (lastNudge != null &&
        DateTime.now().difference(lastNudge).inSeconds <
            FriendShareController._nudgeDebounceSeconds) {
      return;
    }
    try {
      await FirebaseFunctions.instance.httpsCallable('SocialNudge').call({
        'senderId': _authService.currentUser?.uid,
        'recipientUid': friendUid,
        'filename': filename,
      });
      _lastNudgeTimes[friendUid] = DateTime.now();
    } catch (e) {
      Get.log('FriendShare: nudge failed (non-fatal): $e');
    }
  }
}
