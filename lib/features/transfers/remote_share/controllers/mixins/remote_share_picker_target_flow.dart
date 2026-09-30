part of '../remote_share_workflow.dart';

mixin _RemoteSharePickerTargetFlowMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin {
  Future<bool> pickFilesForSend({
    bool replaceSelection = true,
    bool allowRecentSuggestions = true,
  });
  void replaceSelectedFiles(Iterable<ShareableFile> files);
  Future<void> showSendTargetPicker({
    bool pickIfEmpty = false,
    bool allowChangeFiles = true,
  });

  Future<bool> pickAndSendToDevice(DeviceModel device) async {
    final picked = await pickFilesForSend(
      replaceSelection: true,
      allowRecentSuggestions: false,
    );
    if (!picked || selectedFiles.isEmpty) {
      return false;
    }
    await sendFilesToDeviceAndRemember(device);
    return true;
  }

  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error('You must be signed in to send files');
      return;
    }
    await _sendDirectFilesToTargetBatch(
      this,
      files: files,
      targetUid: myUid,
      targetDeviceId: device.id,
      displayName: device.name,
      telemetryType: 'remote_device_send',
      preference: DirectTransferPreference.auto,
      sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
    );
  }

  Future<DirectTransferConnection?> prepareDeviceConnection(
    DeviceModel device,
  ) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return null;
    return _directTransferService.connectToTarget(
      target: DirectTransferTarget(
        recipientUid: uid,
        recipientDeviceId: device.id,
        displayName: device.name,
        sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
      ),
      allowLan: false,
      onStatus: (status, {detail}) {},
    );
  }

  Future<void> sendPreparedFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
    DirectTransferConnection connection,
  ) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) throw StateError('You must be signed in to send files.');
    await _sendDirectFilesToTargetBatch(
      this,
      files: files,
      targetUid: uid,
      targetDeviceId: device.id,
      displayName: device.name,
      telemetryType: 'remote_device_send',
      preference: DirectTransferPreference.auto,
      sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
      preparedConnection: connection,
    );
  }

  Future<void> disposePreparedConnection(
    DirectTransferConnection connection,
  ) =>
      _directTransferService.closeConnection(
        connection: connection,
        reason: 'route_race_lost',
      );

  Future<void> sendFilesToDeviceAndRemember(DeviceModel device) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error('You must be signed in to send files');
      return;
    }
    Zap.find<SendTargetPreferencesService>().markDeviceUsed(
      ownerUid: myUid,
      device: device,
    );
    await sendSelectedFilesToDevice(device);
  }

  Future<bool> resendRecentFileToDevice(
    DeviceModel device, {
    required String filePath,
    required String fileName,
    int? fileSize,
  }) async {
    if (kIsWeb) {
      AppToast.info(
        'Recent resend is unavailable here',
        detail: 'Use the regular picker to choose files in the browser.',
      );
      return false;
    }
    final file = File(filePath);
    if (!await file.exists()) {
      AppToast.info(
        'Last file is no longer available',
        detail: 'Choose another file to send to ${device.name}.',
      );
      return false;
    }
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error('You must be signed in to send files');
      return false;
    }
    final effectiveSize = fileSize ?? await file.length();
    Zap.find<SendTargetPreferencesService>().markDeviceUsed(
      ownerUid: myUid,
      device: device,
    );
    await Zap.find<SmartTransferCoordinator>().sendToDevice(
      device,
      [
        ShareableFile(
          name: fileName,
          path: filePath,
          size: effectiveSize,
        ),
      ],
      mode: sendMode.value,
    );
    return true;
  }

  Future<void> sendFilesToFriendAndRemember(Friend friend) async {
    Zap.find<SendTargetPreferencesService>().markFriendUsed(friend);
    final displayName = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    await sendSelectedFilesToFriend(friend.friendUserId, displayName);
  }

  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  ) async {
    if (!_ensureAuthenticatedForSend()) return;
    final displayName = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    Zap.find<SendTargetPreferencesService>().markFriendUsed(friend);
    await Zap.find<FriendShareRuntimeService>().queueSendBatch(
      files,
      friend.friendUserId,
      friendName: displayName,
    );
  }

  Future<void> prepareFilesForPicker(List<ShareableFile> files) async {
    replaceSelectedFiles(files);
    if (Zap.currentRoute != AppRoutes.fileSelection) {
      await Zap.toNamed(AppRoutes.fileSelection);
      return;
    }
    await showSendTargetPicker(
      pickIfEmpty: false,
      allowChangeFiles: false,
    );
  }

  Future<bool> _sendSelectedFilesToDirectTarget({
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
    bool pickIfEmpty = false,
  }) async {
    if (!_ensureAuthenticatedForSend()) return false;
    if (sendMode.value == TransferSendMode.local) {
      AppToast.info('Local connection unavailable',
          detail:
              'Choose a device on the same Wi-Fi or hotspot, or use Remote.');
      return false;
    }
    if (pickIfEmpty && selectedFiles.isEmpty) {
      await pickFilesForSend(
        replaceSelection: true,
        allowRecentSuggestions: false,
      );
    }

    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return false;

    try {
      await _sendDirectFilesToTargetBatch(
        this,
        files: files,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
      );
      selectedFiles.clear();
      if (Zap.currentRoute == AppRoutes.fileSelection) {
        Zap.back();
      }
      AppToast.success(
        'Transfer started',
        detail: '${files.length} file(s) queued for $displayName.',
      );
      return true;
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Transfer failed',
        fallbackDetail: 'Could not reach target device. Retry in a moment.',
      );
      return false;
    }
  }
}
