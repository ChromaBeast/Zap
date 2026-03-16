part of 'remote_share_controller.dart';

mixin _RemoteShareSendMixin on _RemoteShareStateMixin {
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

  Future<void> initiateTransferByEmail(
      PlatformFile file, String email) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);
      final user = await _requestService.searchUserByEmail(email);
      Get.back();
      if (user == null) {
        AppToast.error('User with email $email not found');
        return;
      }
      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      AppToast.error('Failed to resolve user', detail: e.toString());
    }
  }

  Future<void> initiateUserTransfer(
      PlatformFile file, String targetUid) async {
    if (!await _preflightFriendTransfer(file, targetUid)) return;

    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = transferId;
    _addTransfer({
      'id': transferId,
      'fileName': file.name,
      'status': 'Preparing...',
      'progress': 0.0,
      'isDownload': false,
    });
    _telemetry.start(transferId, type: 'remote_friend_send', context: {
      'targetUid': targetUid,
      'fileName': file.name,
      'fileSize': file.size,
    });

    final rateWait = _requestService.rateLimitRemaining(targetUid);
    if (rateWait != null) {
      _applyRateLimitToTransfer(transferId, targetUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      _updateTransfer(transferId, status: 'Notifying friend...');
      await _sendFriendNudge(targetUid, file.name);
      _updateTransfer(transferId, status: 'Creating request...');
      final requestId = await _requestService.sendRequest(
          recipientUid: targetUid,
          fileName: file.name,
          fileSize: file.size);
      _requestService.recordRequestSent(targetUid);
      _telemetry.event(transferId, 'request_sent',
          data: {'requestId': requestId});

      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      StreamSubscription<DatabaseEvent>? streamSub;
      Timer? fallbackTimer;
      void cancelListeners() {
        streamSub?.cancel();
        fallbackTimer?.cancel();
      }

      streamSub =
          _requestService.watchRequest(targetUid, requestId).listen((event) {
        final data = event.snapshot.value as Map?;
        if (data == null) return;
        final status = data['status'];
        if (status == 'accepted') {
          cancelListeners();
          Get.back();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          _startTransferToUserDevice(file, targetUid, data['acceptedDeviceId'],
              transferId: transferId);
        } else if (status == 'rejected') {
          cancelListeners();
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          Get.back();
          _updateTransfer(transferId, status: 'Rejected');
          _scheduleTransferCleanup(transferId);
          AppToast.info('Transfer rejected by recipient');
          _telemetry.end(transferId, 'rejected');
        }
      });

      fallbackTimer = Timer(const Duration(seconds: 60), () {
        streamSub?.cancel();
        if (Get.isDialogOpen ?? false) Get.back();
        _updateTransfer(transferId, status: 'No response');
        _scheduleTransferCleanup(transferId);
        AppToast.info('No response from recipient');
        _telemetry.end(transferId, 'timeout');
      });
    } on FirebaseFunctionsException catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      if (e.code == 'resource-exhausted') {
        _applyRateLimitToTransfer(transferId, targetUid,
            serverTriggered: true);
        return;
      }
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.message ?? e.code);
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request',
          detail: e.message ?? e.toString());
      _telemetry.end(transferId, 'failed',
          data: {'code': e.code, 'message': e.message});
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.toString());
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request', detail: e.toString());
      _telemetry.end(transferId, 'failed', data: {'error': e.toString()});
    }
  }

  Future<void> _startTransferToUserDevice(
      PlatformFile file, String targetUid, String targetDeviceId,
      {String? transferId}) async {
    final myDeviceId = _deviceService.currentDeviceId;
    if (myDeviceId == null) {
      final effectiveId = transferId ?? _currentTransferId;
      if (effectiveId != null) {
        _updateTransfer(effectiveId,
            status: 'Failed (prepare)', detail: 'Device not ready');
        _scheduleTransferCleanup(effectiveId);
      }
      if (transferId != null) _telemetry.end(transferId, 'no-device-id');
      return;
    }
    final sessionId = await _sessionService.createSession(
        recipientUid: targetUid,
        recipientDeviceId: targetDeviceId,
        senderDeviceId: myDeviceId);
    await _webRTCManager.startConnection(targetDeviceId,
        targetUserId: targetUid, transferSessionId: sessionId);

    final effectiveTransferId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = effectiveTransferId;
    final existingIdx = _activeRemoteTransfers
        .indexWhere((t) => t['id'] == effectiveTransferId);
    if (existingIdx == -1) {
      _addTransfer({
        'id': effectiveTransferId,
        'fileName': file.name,
        'status': 'Connecting...',
        'progress': 0.0,
        'isDownload': false,
      });
    } else {
      _updateTransfer(effectiveTransferId, status: 'Connecting...');
    }
    try {
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
      _updateTransfer(effectiveTransferId, status: 'Sending...');
      _telemetry.event(effectiveTransferId, 'webrtc_connected');
      await _webRTCManager.sendData(
        transferId: effectiveTransferId,
        name: file.name,
        size: file.size,
        createStream: (offset) => kIsWeb
            ? file.readStream ?? Stream.value(file.bytes!.toList())
            : File(file.path!).openRead(offset),
      );
      _telemetry.end(effectiveTransferId, 'completed');
    } on TimeoutException {
      _updateTransfer(effectiveTransferId,
          status: 'Failed (connect)',
          detail: 'Connection timed out. Please retry.');
      _scheduleTransferCleanup(effectiveTransferId);
      AppToast.error('Connection timed out',
          detail: 'Check your network and try again.');
      _telemetry.end(effectiveTransferId, 'timeout');
    } catch (e) {
      _updateTransfer(effectiveTransferId,
          status: 'Failed (send)', detail: e.toString());
      _scheduleTransferCleanup(effectiveTransferId);
      Get.log('User transfer failed: $e');
      _telemetry.end(effectiveTransferId, 'failed',
          data: {'error': e.toString()});
    }
  }

  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      if (_deviceService.currentDeviceId == null) {
        AppToast.error('Device not registered yet, try again');
        return;
      }
      final result = await FilePicker.platform
          .pickFiles(withReadStream: kIsWeb, allowMultiple: true);
      if (result == null) return;
      for (final file in result.files) {
        await _initiateTransfer(file, device);
      }
    } catch (e) {
      AppToast.error('Remote transfer failed', detail: e.toString());
      final id = _currentTransferId;
      if (id != null) {
        _updateTransfer(id, status: 'Failed (send)', detail: e.toString());
        _scheduleTransferCleanup(id);
      }
    }
  }

  @override
  Future<void> _initiateTransfer(PlatformFile file, DeviceModel device) async {
    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = transferId;
    _addTransfer({
      'id': transferId,
      'fileName': file.name,
      'status': 'Connecting...',
      'progress': 0.0,
      'isDownload': false,
    });
    await _sendSocialNudge(device.id, file.name);
    _updateTransfer(transferId, status: 'Connecting...');

    final myDeviceId = _deviceService.currentDeviceId;
    final myUid = _authService.currentUser?.uid;
    if (myDeviceId == null || myUid == null) {
      _updateTransfer(transferId,
          status: 'Failed (prepare)', detail: 'Device not ready');
      _scheduleTransferCleanup(transferId);
      return;
    }
    final sessionId = await _sessionService.createSession(
        recipientUid: myUid,
        recipientDeviceId: device.id,
        senderDeviceId: myDeviceId);
    await _webRTCManager.startConnection(device.id,
        targetUserId: myUid, transferSessionId: sessionId);
    try {
      await _webRTCManager.waitUntilConnected(timeoutSeconds: 45);
    } on TimeoutException {
      _updateTransfer(transferId,
          status: 'Failed (connect)',
          detail: 'Connection timed out. Please retry.');
      _scheduleTransferCleanup(transferId);
      AppToast.error('Connection timed out',
          detail: 'Check your network and try again.');
      _telemetry.end(transferId, 'timeout');
      return;
    }
    _updateTransfer(transferId, status: 'Waiting for acceptance...');
    await _webRTCManager.sendData(
      transferId: transferId,
      name: file.name,
      size: file.size,
      createStream: (offset) => kIsWeb
          ? file.readStream ?? Stream.value(file.bytes!.toList())
          : File(file.path!).openRead(offset),
    );
  }

  Future<void> pickFiles(
      {FileType type = FileType.any,
      List<String>? allowedExtensions}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: type == FileType.custom ? allowedExtensions : null,
        withReadStream: kIsWeb,
        allowMultiple: true,
      );
      if (result != null) selectedFiles.addAll(result.files);
    } catch (e) {
      AppToast.error('Failed to pick files', detail: e.toString());
    }
  }

  void removeSelectedFile(PlatformFile file) => selectedFiles.remove(file);

  @override
  Future<void> sendSelectedFilesToDevice(DeviceModel device) async {
    final localCtrl = Get.find<LocalShareController>();
    for (final file in selectedFiles) {
      await localCtrl.sendToDevice(file, device);
    }
    AppToast.loading(
        'Sending ${selectedFiles.length} file(s) → ${device.name}');
    selectedFiles.clear();
  }

  @override
  Future<void> sendSelectedFilesToFriend(
      String targetUid, String friendName) async {
    final friendCtrl = Get.find<FriendShareController>();
    final files = List<PlatformFile>.from(selectedFiles);
    if (files.isEmpty) return;
    unawaited(
        friendCtrl.queueSendBatch(files, targetUid, friendName: friendName));
    selectedFiles.clear();
  }
}
